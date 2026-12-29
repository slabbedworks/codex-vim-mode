import Cocoa
import ApplicationServices

func asElement(_ value: CFTypeRef?) -> AXUIElement? {
    guard let value, CFGetTypeID(value) == AXUIElementGetTypeID() else { return nil }
    return (value as! AXUIElement)
}
func belongs(_ element: AXUIElement, _ pid: pid_t) -> Bool {
    var owner: pid_t = 0
    return AXUIElementGetPid(element,&owner) == .success && owner == pid
}
func focused(_ pid: pid_t) -> (AXUIElement?,String) {
    let app = AXUIElementCreateApplication(pid)
    let system = AXUIElementCreateSystemWide()
    var errors = [String]()
    for root in [app,system] {
        AXUIElementSetMessagingTimeout(root,0.08)
        var value: CFTypeRef?
        let err = AXUIElementCopyAttributeValue(root,kAXFocusedUIElementAttribute as CFString,&value)
        if let element = asElement(value), belongs(element,pid) {
            AXUIElementSetMessagingTimeout(element,0.08)
            return (element,attr(element,kAXRoleAttribute) as? String ?? "Unknown role")
        }
        errors.append(String(err.rawValue))
    }
    return (nil,"No focus (" + errors.joined(separator:"/") + ")")
}
func fieldRole(_ node: AXUIElement) -> String? {
    guard let role = attr(node,kAXRoleAttribute) as? String,
          ["AXTextField","AXTextArea"].contains(role) else { return nil }
    let subrole = attr(node,kAXSubroleAttribute) as? String
    return subrole == "AXSecureTextField" || subrole == "AXSearchField" ? nil : role
}
func fileField(_ node: AXUIElement) -> Bool {
    guard let role = fieldRole(node) else { return false }
    for key in [kAXDescriptionAttribute,kAXTitleAttribute,"AXLabel","AXHelp"] {
        if let name = attr(node,key) as? String, EditorFocus.matches(role:role,label:name) { return true }
    }
    return false
}
// A click may land on an individual syntax token nested under the editable textbox.
func clickedEditor(_ point: CGPoint, pid: pid_t) -> AXUIElement? {
    let app = AXUIElementCreateApplication(pid)
    AXUIElementSetMessagingTimeout(app,0.1)
    var hit: AXUIElement?
    guard AXUIElementCopyElementAtPosition(app,Float(point.x),Float(point.y),&hit) == .success else { return nil }
    for _ in 0..<12 {
        guard let node = hit, belongs(node,pid) else { return nil }
        AXUIElementSetMessagingTimeout(node,0.06)
        let role = attr(node,kAXRoleAttribute) as? String ?? ""
        if ["AXTextField","AXTextArea"].contains(role) {
            return fileField(node) ? node : nil
        }
        if ["AXWebArea","AXWindow","AXButton","AXLink","AXSearchField"].contains(role) { break }
        hit = asElement(attr(node,kAXParentAttribute))
    }
    return nil
}
