@main struct Tests {
    static func main() {
        var passed = 0
        func check(_ keys: [String], _ expected:[String], _ mode:Vim.Mode = .normal) {
            var state = Vim()
            let result = keys.flatMap { state.key($0) ?? ["pass"] }
            precondition(result == expected && state.mode == mode, "\(keys): \(result), \(state)")
            passed += 1
        }
        check(["i","x","esc","l"],["pass","left","right"])
        check(["2","k","j"],["up","up","down"])
        check(["g","g","G"],["cmd+up","cmd+down"])
        check(["3","G"],["cmd+up","down","down"])
        check(["0","$","w","b"],["cmd+left","cmd+right","opt+right","opt+left"])
        check(["c","i","w"],["opt+right","opt+left","shift+opt+right","cmd+x"],.insert)
        check(["d","esc","j"],["down"])
        check(["d","d"],["cmd+left","shift+cmd+right","shift+right","cmd+x"])
        check(["y","y","p"],["cmd+left","shift+cmd+right","shift+right","cmd+c","left","cmd+right","right","cmd+v"])
        check(["v","l","y"],["shift+right","shift+right","cmd+c","left"])
        check(["V","d"],["cmd+left","shift+cmd+right","shift+right","cmd+x"])
        check(["u","ctrl+r"],["cmd+z","cmd+shift+z"])
        check([":","w","return"],["cmd+s"])
        check(["o","esc","A"],["cmd+right","return","cmd+right"],.insert)
        check(["d","w"],["shift+opt+right","cmd+x"])
        check(["x","i","return"],["shift+right","cmd+x","pass"],.insert)
        check(["9","9","9","h"],Array(repeating:"left",count:99))
        print("\(passed) command sequence tests passed")
    }
}
