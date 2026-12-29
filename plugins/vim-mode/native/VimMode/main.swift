import Cocoa
import ApplicationServices

let bundle = "com.openai.codex"
func attr(_ element: AXUIElement, _ name: String) -> CFTypeRef? {
    var value: CFTypeRef?
    guard AXUIElementCopyAttributeValue(element,name as CFString,&value) == .success else { return nil }
    return value
}
final class Controller: NSObject {
    let item = NSStatusBar.system.statusItem(withLength:NSStatusItem.variableLength)
    var tap: CFMachPort?
    var source: CFRunLoopSource?
    var session = FocusSession<AXUIElement>()
    var pid: pid_t = 0
    var vim = Vim()
    var notice = ""
    var active = false
    let status = NSMenuItem(title:"Waiting for editor",action:nil,keyEquivalent:"")
    var nextProbe = Date.distantPast
    var clickTarget: AXUIElement?
    var lastClick = 0
    func clearFocus() {
        lastClick += 1
        clickTarget = nil
        session = FocusSession()
        vim = Vim()
        notice = ""
        nextProbe = .distantPast
    }
    func click(_ point: CGPoint) {
        let ticket = lastClick + 1
        lastClick = ticket
        clickTarget = nil
        nextProbe = .distantPast
        DispatchQueue.main.asyncAfter(deadline:.now()+0.06) { [weak self] in
            guard let self, self.lastClick == ticket, self.active,
                  NSWorkspace.shared.frontmostApplication?.processIdentifier == self.pid else { return }
            self.clickTarget = clickedEditor(point,pid:self.pid)
            self.nextProbe = .distantPast
            self.syncFocus()
        }
    }
    var requestedAccessibility = false
    func start() {
        let menu = NSMenu()
        for (label,selector) in [("Automatic in file editors • ⌃⌥V to toggle",nil),("Pause for this field",#selector(stop)),("Enable Accessibility…",#selector(authorize)),("Quit VimMode",#selector(quit))] as [(String,Selector?)] {
            let entry = NSMenuItem(title:label,action:selector,keyEquivalent:"")
            entry.target = self
            menu.addItem(entry)
        }
        menu.insertItem(status,at:0)
        item.menu = menu
        update()
        Timer.scheduledTimer(withTimeInterval:0.2,repeats:true) { [self] _ in update() }
        if !AXIsProcessTrusted() { authorize() }
    }
    @objc func authorize() {
        let opts = ["AXTrustedCheckOptionPrompt":true] as CFDictionary
        if AXIsProcessTrustedWithOptions(opts) { update() }
    }
    @objc func quit() { NSApp.terminate(nil) }
    @objc func stop() { session.pause(); status.title = "Paused"; vim = Vim(); notice = ""; render() }
    func render() {
        let label = !session.enabled ? (notice.isEmpty ? "Vim –" : notice) : "Vim "+vim.label
        if item.button?.title != label { item.button?.title = label }
        item.button?.toolTip = "VimMode • Control Option V toggles the focused Codex editor"
    }
    func update() {
        let front = NSWorkspace.shared.frontmostApplication
        let trusted = AXIsProcessTrusted()
        if !trusted || front?.bundleIdentifier != bundle {
            if let tap { CGEvent.tapEnable(tap:tap, enable:false) }
            active = false
            if !trusted { status.title = "Accessibility permission required" }
            if session.current != nil || clickTarget != nil { clearFocus() }
            notice = trusted ? "" : "Vim ⚠"
            render()
            return
        }
        if !active {
            if pid != front!.processIdentifier {
                if let tap { CFMachPortInvalidate(tap) }
                tap = nil; source = nil; clearFocus(); requestedAccessibility = false
            }
            pid = front!.processIdentifier
            if !requestedAccessibility {
                // Ask Chromium to expose its accessibility tree for the editor.
                let app = AXUIElementCreateApplication(pid)
                AXUIElementSetMessagingTimeout(app,0.15)
                AXUIElementSetAttributeValue(app, "AXManualAccessibility" as CFString, kCFBooleanTrue)
                AXUIElementSetAttributeValue(app, "AXEnhancedUserInterface" as CFString, kCFBooleanTrue)
                requestedAccessibility = true
            }
            if tap == nil {
                tap = CGEvent.tapCreateForPid(pid:pid,place:.headInsertEventTap,options:.defaultTap,
                    eventsOfInterest:(1 << CGEventType.keyDown.rawValue) | (1 << CGEventType.leftMouseDown.rawValue) | (1 << CGEventType.rightMouseDown.rawValue),callback:{ _, type, event, info in
                        let c = Unmanaged<Controller>.fromOpaque(info!).takeUnretainedValue()
                        if type == .leftMouseDown || type == .rightMouseDown {
                            c.click(event.location)
                            return Unmanaged.passUnretained(event)
                        }
                        if type != .keyDown { c.clearFocus(); c.active = false; return Unmanaged.passUnretained(event) }
                        if event.getIntegerValueField(.eventSourceUserData) != marker && c.handle(event) { return nil }
                        return Unmanaged.passUnretained(event)
                    },userInfo:Unmanaged.passUnretained(self).toOpaque())
                if let tap {
                    source = CFMachPortCreateRunLoopSource(nil,tap,0)
                    CFRunLoopAddSource(CFRunLoopGetMain(),source,.commonModes)
                }
            }
            if let tap { CGEvent.tapEnable(tap:tap,enable:true); active = true; notice = "" }
            else { notice = "Vim ⚠"; status.title = "Keyboard event tap unavailable" }
        }
        if active { syncFocus() }
        render()
    }
    func syncFocus() {
        let (raw,role) = focused(pid)
        let fallback = EditorFocus.canUseClick(role:role, missing:raw == nil)
        if !fallback && raw != clickTarget { clickTarget = nil }
        // Never let a stale click override a different text field.
        var element = raw
        if fallback, let clicked = clickTarget {
            if attr(clicked,kAXFocusedAttribute) as? Bool == true && fieldRole(clicked) != nil {
                element = clicked
            } else { clickTarget = nil }
        }
        if session.current == element && Date() < nextProbe { return }
        nextProbe = Date().addingTimeInterval(0.2)
        var reason = role
        let changed = session.focus(element, detect: {
            guard let element, let field = fieldRole(element) else { return false }
            if fileField(element) { reason = "File editor • " + field; return true }
            reason = field + " • no filename"
            return false
        })
        if changed || (!session.enabled && !session.paused) {
            if status.title != reason { status.title = reason }
        }
        if changed { vim = Vim(); notice = ""; render() }
    }
    func handle(_ event: CGEvent) -> Bool {
        let code = event.getIntegerValueField(.keyboardEventKeycode)
        let flags = event.flags.intersection([.maskControl,.maskAlternate,.maskCommand,.maskShift])
        let toggle = code == 9 && flags == [.maskControl,.maskAlternate]
        guard active, NSWorkspace.shared.frontmostApplication?.processIdentifier == pid else { return false }
        syncFocus()
        if toggle {
            if event.getIntegerValueField(.keyboardEventAutorepeat) != 0 { return true }
            guard let e = session.current, fieldRole(e) != nil else {
                notice = "Vim ?"; render(); return true
            }
            session.toggle()
            status.title = session.enabled ? "Manually enabled" : "Paused"
            vim = Vim()
            render()
            return true
        }
        guard session.enabled else { return false }
        guard let keys = vim.translate(event) else { return false }
        if keys == ["cmd+f"] { clickTarget = nil; stop() }
        for shortcut in keys {
            for generated in events(shortcut) { generated.postToPid(pid) }
        }
        render()
        return true
    }
}
if CommandLine.arguments.contains("--check") {
    print(AXIsProcessTrusted() ? "Accessibility authorized" : "Accessibility required")
    exit(0)
}
if CommandLine.arguments.contains("--startup-check") {
    let state = AXIsProcessTrusted() ? "authorized" : "permission required"
    FileHandle.standardOutput.write(Data("Accessibility: \(state)\n".utf8))
}
let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let controller = Controller()
controller.start()
app.run()
