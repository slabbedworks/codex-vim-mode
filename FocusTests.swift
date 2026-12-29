@main struct FocusTests {
    static func main() {
        for name in ["values.yaml","/tmp/test file.swift",".gitignore","Dockerfile","README.md","vim-check.txt"] {
            precondition(EditorFocus.matches(role:"AXTextArea",label:name))
        }
        for name in ["","Ask Codex","Message","Search files","Terminal","https://example.com","Find in values.yaml\n"] {
            precondition(!EditorFocus.matches(role:"AXTextArea",label:name))
        }
        precondition(EditorFocus.matches(role:"AXTextField",label:"values.yaml"))
        var session = FocusSession<Int>()
        precondition(session.focus(1) { true } && session.enabled)
        session.toggle()
        precondition(!session.focus(1) { true } && !session.enabled)
        session.toggle()
        precondition(session.enabled)
        precondition(session.focus(2) { false } && !session.enabled)
        precondition(session.focus(1) { true } && session.enabled)
        session.pause()
        precondition(!session.focus(1) { true } && !session.enabled)
        precondition(session.focus(nil) { true } && !session.enabled)
        precondition(session.focus(3) { false } && !session.enabled)
        precondition(session.focus(3) { true } && session.enabled)
        precondition(!session.focus(3) { false } && session.enabled)
        precondition(!EditorFocus.matches(role:"AXSearchField",label:"values.yaml"))
        precondition(!EditorFocus.matches(role:"AXTextField",label:"Ask Codex"))
        for role in ["AXTextArea","AXTextField","AXSearchField","AXSecureTextField","AXButton"] {
            precondition(!EditorFocus.canUseClick(role:role,missing:false))
        }
        precondition(EditorFocus.canUseClick(role:"AXGroup",missing:false))
        precondition(EditorFocus.canUseClick(role:"",missing:true))
        precondition(!FocusSession<Int>().paused)
        print("34 focus checks passed")
    }
}
