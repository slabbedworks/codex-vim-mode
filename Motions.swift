// Commands are expressed as native Mac editor shortcuts, in order.
struct Vim {
    enum Mode: String { case normal = "N", insert = "I", visual = "V", line = "VL", command = ":" }
    var mode = Mode.normal
    var pending = ""
    var count = 0
    var inserted = false
    var operatorCount = 1
    var lineRegister = false
    var label: String { mode.rawValue + (count > 0 ? String(count) : "") + pending }
    mutating func reset() { pending = ""; count = 0; operatorCount = 1 }
    mutating func key(_ key: String) -> [String]? {
        if key == "esc" {
            let old = mode
            mode = .normal
            reset()
            let stepBack = old == .insert && inserted
            inserted = false
            return stepBack || old == .visual || old == .line ? ["left"] : []
        }
        if mode == .insert {
            inserted = key == "text" || (key.count == 1 && key != "")
            return nil
        }
        if mode == .command {
            if key == "w" && pending.isEmpty { pending = "w"; return [] }
            let save = key == "return" && pending == "w"
            mode = .normal
            reset()
            return save ? ["cmd+s"] : []
        }
        if let digit = Int(key), digit > 0 || count > 0 {
            count = min(count * 10 + digit, 99)
            return []
        }
        let n = min(99, operatorCount * max(1, count))
        let multi = count > 0
        let visual = mode == .visual || mode == .line
        let op = pending
        let cmd = op + key
        if ["g","y","d","c","di","ci","yi"].contains(cmd) && (!visual || cmd == "g") {
            if ["d","c","y"].contains(cmd) { operatorCount = n; count = 0 }
            pending = cmd
            return []
        }
        reset()
        func times(_ s: String, _ k: Int) -> [String] { Array(repeating:s, count:k) }
        func line(_ size: Int) -> [String] {
            ["cmd+left"] + times("shift+down", size-1) + ["shift+cmd+right","shift+right"]
        }
        if visual && ["x","d","y","c","p"].contains(key) {
            lineRegister = mode == .line && key != "p"
            mode = key == "c" ? .insert : .normal
            if key == "p" { return ["cmd+v"] }
            return key == "y" ? ["cmd+c","left"] : ["cmd+x"]
        }
        if !visual {
            switch cmd {
            case ":": mode = .command; return []
            case "i","a","I","A","o","O","s","C":
                mode = .insert
                if cmd == "s" || cmd == "C" { lineRegister = false }
                return ["i":[],"a":["right"],"I":["cmd+left"],"A":["cmd+right"],
                        "o":["cmd+right","return"],"O":["cmd+left","return","up","cmd+left"],
                        "s":times("shift+right",n) + ["cmd+x"],"C":["shift+cmd+right","cmd+x"]][cmd]
            case "v": mode = .visual; return ["shift+right"]
            case "V": mode = .line; return line(n)
            case "dd","yy","Y":
                lineRegister = true
                return line(n) + (cmd == "dd" ? ["cmd+x"] : ["cmd+c","left"])
            case "cc","S":
                lineRegister = false
                mode = .insert
                if cmd == "s" || cmd == "C" { lineRegister = false }
                return ["cmd+left"] + times("shift+down",n-1) + ["shift+cmd+right","cmd+x"]
            case "ciw","diw","yiw":
                mode = cmd == "ciw" ? .insert : .normal
                lineRegister = false
                return ["opt+right","opt+left"] + times("shift+opt+right",n) + (cmd == "yiw" ? ["cmd+c","left"] : ["cmd+x"])
            case "x","X":
                lineRegister = false
                return times(cmd == "x" ? "shift+right" : "shift+left", n) + ["cmd+x"]
            case "D": lineRegister = false; return ["shift+cmd+right","cmd+x"]
            case "u","ctrl+r": return times(cmd == "u" ? "cmd+z" : "cmd+shift+z", n)
            case "p","P":
                let start = lineRegister ? (cmd == "p" ? ["cmd+right","right"] : ["cmd+left"]) : (cmd == "p" ? ["right"] : [])
                return start + times("cmd+v",n)
            case "/": mode = .insert; return ["cmd+f"]
            case "n","N": return [cmd == "n" ? "cmd+g" : "cmd+shift+g"]
            default: break
            }
        }
        if mode == .line {
            if key == "j" { return Array(repeating:["shift+cmd+right","shift+right"],count:n).flatMap { $0 } }
            if key == "k" { return times("shift+up",n) }
            return []
        }
        let operating = ["d","c","y"].contains(op)
        let motion = operating ? key : cmd
        let moves = ["h":"left","j":"down","k":"up","l":"right","w":"opt+right","b":"opt+left","e":"opt+right",
                     "0":"cmd+left","^":"cmd+left","$":"cmd+right","G":"cmd+down","gg":"cmd+up",
                     "ctrl+d":"pagedown","ctrl+u":"pageup","left":"left","right":"right","up":"up","down":"down"]
        guard let move = moves[motion] else { return [] }
        let prefix = visual || operating ? "shift+" : ""
        var result = (motion == "gg" || motion == "G") && multi
            ? [prefix+"cmd+up"] + times(prefix+"down",n-1)
            : times(prefix+move, n)
        if operating {
            lineRegister = false
            mode = op == "c" ? .insert : .normal
            result += op == "y" ? ["cmd+c","left"] : ["cmd+x"]
        }
        return result
    }
}
