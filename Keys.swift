import Cocoa
let marker: Int64 = 0x56494D4B
let keycodes: [String: CGKeyCode] = ["left":123,"right":124,"down":125,"up":126,"return":36,"backspace":51,"delete":117,"pageup":116,"pagedown":121,"x":7,"c":8,"v":9,"s":1,"z":6,"f":3,"g":5]
func events(_ shortcut: String) -> [CGEvent] {
    let parts = shortcut.split(separator:"+")
    guard let code = keycodes[String(parts.last!)] else { return [] }
    var flags = CGEventFlags()
    if parts.contains("cmd") { flags.insert(.maskCommand) }
    if parts.contains("shift") { flags.insert(.maskShift) }
    if parts.contains("opt") { flags.insert(.maskAlternate) }
    if (123...126).contains(code) { flags.formUnion([.maskNumericPad,.maskSecondaryFn]) }
    return [true,false].compactMap { down in
        guard let event = CGEvent(keyboardEventSource:nil,virtualKey:code,keyDown:down) else {return nil}
        event.flags = flags
        event.setIntegerValueField(.eventSourceUserData,value:marker)
        return event
    }
}
extension Vim {
    mutating func translate(_ event: CGEvent) -> [String]? {
        let code = event.getIntegerValueField(.keyboardEventKeycode)
        let flags = event.flags.intersection([.maskControl,.maskAlternate,.maskCommand,.maskShift])
        guard event.type == .keyDown, event.getIntegerValueField(.eventSourceUserData) != marker else { return nil }
        if !flags.intersection([.maskAlternate,.maskCommand]).isEmpty { return nil }
        if mode == .insert && code != 53 {
            // Track only whether the last event produced text, never the inserted character.
            inserted = flags.isSubset(of: .maskShift) && ![36,48,51,76,117,123,124,125,126].contains(code)
            return nil
        }
        let special: [Int64:String] = [53:"esc",36:"return",123:"left",124:"right",125:"down",126:"up"]
        var key = special[code] ?? ""
        if flags.contains(.maskControl) {
            guard let ctrl = [15:"ctrl+r",2:"ctrl+d",32:"ctrl+u"][Int(code)] else { return nil }
            key = ctrl
        } else if key.isEmpty {
            var unit: UniChar = 0
            var length = 0
            event.keyboardGetUnicodeString(maxStringLength:1,actualStringLength:&length,unicodeString:&unit)
            if length == 1, unit < 128 { key = String(UnicodeScalar(unit)!) }
        }
        return self.key(key)
    }
}
