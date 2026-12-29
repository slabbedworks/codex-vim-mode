import Foundation

enum EditorFocus {
    static func canUseClick(role: String, missing: Bool) -> Bool {
        missing || ["AXGroup","AXWebArea","AXWindow","AXStaticText","AXApplication"].contains(role)
    }
    // Pierre sets the multiline textbox's accessible name to the file name.
    static func matches(role: String, label: String) -> Bool {
        guard ["AXTextArea","AXTextField"].contains(role), !label.isEmpty, !label.contains("\n"),
              !label.contains("://"), !label.hasSuffix("/") else { return false }
        let name = (label as NSString).lastPathComponent
        if ["Dockerfile","Makefile","Jenkinsfile","Gemfile","Rakefile","Procfile","Tiltfile","Brewfile","LICENSE","README","Vagrantfile","Justfile","Podfile","BUILD","WORKSPACE"].contains(name) { return true }
        if name.hasPrefix("."), name.count > 1, !name.contains(" ") { return true }
        let ext = (name as NSString).pathExtension
        return !ext.isEmpty && ext.count <= 32 && ext.allSatisfy { $0.isLetter || $0.isNumber || "_+-".contains($0) }
    }
}

struct FocusSession<Element: Equatable> {
    private(set) var current: Element?
    private(set) var enabled = false
    private(set) var paused = false
    mutating func focus(_ element: Element?, detect: () -> Bool) -> Bool {
        if current == element {
            guard element != nil, !paused, !enabled, detect() else { return false }
            enabled = true
            return true
        }
        paused = false
        current = element
        enabled = element != nil && detect()
        return true
    }
    mutating func toggle() {
        if current != nil { enabled.toggle(); paused = !enabled }
    }
    mutating func pause() { enabled = false; paused = true }
}
