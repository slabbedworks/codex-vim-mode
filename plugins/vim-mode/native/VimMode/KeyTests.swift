import Cocoa

@main struct KeyTests {
    static func main() {
        var vim = Vim()
        var passed = 0
        func send(_ code: CGKeyCode, _ text: String, _ expected: [String]?, _ flags:CGEventFlags = []) {
            let event = CGEvent(keyboardEventSource:nil,virtualKey:code,keyDown:true)!
            event.flags = flags
            if !text.isEmpty {
                let units = Array(text.utf16)
                event.keyboardSetUnicodeString(stringLength:units.count,unicodeString:units)
            }
            let actual = vim.translate(event)
            precondition(actual == expected, "Code \(code): \(String(describing:actual))")
            for shortcut in actual ?? [] {
                let pair = events(shortcut)
                precondition(pair.count == 2 && pair[0].type == .keyDown && pair[1].type == .keyUp)
                precondition(pair[0].flags.contains(.maskCommand) == shortcut.contains("cmd+"))
                precondition(pair[0].flags.contains(.maskShift) == shortcut.contains("shift+"))
                precondition(pair[0].flags.contains(.maskAlternate) == shortcut.contains("opt+"))
                precondition(vim.translate(pair[0]) == nil)
            }
            passed += 1
        }
        send(5,"g",[])
        send(5,"g",["cmd+up"])
        send(29,"0",["cmd+left"])
        send(7,"x",["shift+right","cmd+x"])
        send(1,"s",nil,.maskCommand)
        send(34,"i",[])
        send(7,"x",nil)
        send(53,"",["left"])
        send(5,"G",["cmd+down"],.maskShift)
        send(15,"",["cmd+shift+z"],.maskControl)
        send(41,":",[],.maskShift)
        send(13,"w",[])
        send(36,"",["cmd+s"])
        send(123,"",["left"])
        send(9,"v",nil,.maskAlternate)
        print(passed,"keyboard event tests passed")
    }
}
