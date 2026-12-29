import Cocoa

// No windows or system clipboard. Exercise AppKit's text selection and edit behavior.
@main struct EditorTests {
    static func main() {
        _ = NSApplication.shared
        let view = NSTextView(frame:NSRect(x:0,y:0,width:800,height:500))
        view.font = NSFont.monospacedSystemFont(ofSize:14,weight:.regular)
        view.isRichText = false
        var failures = 0, passed = 0
        func check(_ sequence:String, _ expected:String, start:Int = 0, source:String = "alpha beta\nsecond line\nthird line\n") {
            var state = Vim(), clip = ""
            view.string = source
            view.setSelectedRange(NSRange(location:start,length:0))
            for c in sequence {
                guard let events = state.key(c == "⎋" ? "esc" : String(c)) else {
                    view.insertText(String(c),replacementRange:view.selectedRange())
                    continue
                }
                for e in events {
                    switch e {
                    case "left": view.moveLeft(nil)
                    case "right": view.moveRight(nil)
                    case "up": view.moveUp(nil)
                    case "down": view.moveDown(nil)
                    case "shift+right": view.moveRightAndModifySelection(nil)
                    case "shift+left": view.moveLeftAndModifySelection(nil)
                    case "shift+down": view.moveDownAndModifySelection(nil)
                    case "shift+up": view.moveUpAndModifySelection(nil)
                    case "cmd+left": view.moveToBeginningOfLine(nil)
                    case "cmd+right": view.moveToEndOfLine(nil)
                    case "cmd+up": view.moveToBeginningOfDocument(nil)
                    case "cmd+down": view.moveToEndOfDocument(nil)
                    case "shift+cmd+right": view.moveToEndOfLineAndModifySelection(nil)
                    case "shift+cmd+left": view.moveToBeginningOfLineAndModifySelection(nil)
                    case "opt+right": view.moveWordRight(nil)
                    case "opt+left": view.moveWordLeft(nil)
                    case "shift+opt+right": view.moveWordRightAndModifySelection(nil)
                    case "delete": view.deleteForward(nil)
                    case "backspace": view.deleteBackward(nil)
                    case "return": view.insertNewline(nil)
                    case "cmd+x","cmd+c":
                        if view.selectedRange().length > 0 {
                            clip = (view.string as NSString).substring(with:view.selectedRange())
                            if e == "cmd+x" { view.delete(nil) }
                        }
                    case "cmd+v": view.insertText(clip,replacementRange:view.selectedRange())
                    default: fatalError(e)
                    }
                }
            }
            if view.string != expected {
                print("FAILED",sequence,view.string.debugDescription)
                failures += 1
            } else { passed += 1 }
        }
        let tail = "\nsecond line\nthird line\n"
        check("gg0x","lpha beta"+tail,start:14)
        check("dd","second line\nthird line\n",start:4)
        check("2dd","third line\n")
        check("yyp","alpha beta\nalpha beta"+tail)
        check("ciwZ⎋","Z beta"+tail,start:2)
        check("iZ⎋x","alpha beta"+tail)
        check("A!⎋x","alpha beta"+tail)
        check("Vjd","third line\n")
        check("vld","pha beta"+tail)
        check("2Gdd","alpha beta\nthird line\n")
        check("ccFoo⎋","Foo"+tail)
        check("2lX","apha beta"+tail)
        check("xP","alpha beta"+tail)
        check("3xP","alpha beta"+tail)
        check("ddP","alpha beta"+tail)
        check("2d2d","5\n",source:"1\n2\n3\n4\n5\n")
        check("d2d","third line\n")
        check("ohello⎋","alpha beta\nhello"+tail)
        check("Ohello⎋","hello\nalpha beta"+tail)
        print(passed,"passed,",failures,"failed")
        exit(failures == 0 ? 0 : 1)
    }
}
