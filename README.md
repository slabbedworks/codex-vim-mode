# VimMode for the Codex file editor

An experimental macOS menu bar app that translates Vim commands into native editing shortcuts in the Codex desktop app.

**Status** — Automatic editor detection is still being tested. Start with a disposable file. If the menu bar shows `Vim –` or `Vim ?`, commands may appear as literal text.

## Install through Codex

The repository provides a [Codex marketplace](https://developers.openai.com/plugins/build/plugins). The plugin adds a skill for managing VimMode. A separate Swift app handles keystrokes on your Mac. Installing the skill alone does not launch an app or grant Accessibility access.

Use a recent Codex CLI with `codex plugin` support. Register the GitHub repository once.

```sh
codex plugin marketplace add https://github.com/slabbedworks/codex-vim-mode.git
```

In the desktop Plugins directory, select **Slabbedworks** and install **VimMode**. You can also install from the CLI.

```sh
codex plugin add vim-mode@slabbedworks
```

With Xcode or the Xcode Command Line Tools installed, start a local Codex chat and try one of these requests.

- `Use $vim-mode to install and start VimMode on this Mac.`
- `Use $vim-mode to check my installation without changing it.`
- `Use $vim-mode to remove the native helper.`

The scripts manage `~/Applications/VimMode.app` with bundle ID `com.slabbedworks.VimMode`. If an older build has a different ID, quit and move it aside before installing. The installer leaves unrelated apps alone.

To remove both components, quit the helper and request its removal before uninstalling the plugin. Revoke its Accessibility permission in System Settings. Then run `codex plugin remove vim-mode@slabbedworks`. To disconnect the repository, run `codex plugin marketplace remove slabbedworks`.

## Build directly from source

Use macOS with Xcode or the Xcode Command Line Tools installed. Quit any running copy of VimMode before rebuilding.

```sh
git clone https://github.com/slabbedworks/codex-vim-mode.git
cd codex-vim-mode
./build.sh
open ~/Applications/VimMode.app
```

The build runs four test suites and installs an ad hoc signed app. To run the tests and build without replacing your installed copy, use `VIMMODE_DEST="$PWD/VimMode.app" ./build.sh`. The tests exercise command translation, keyboard events, AppKit text editing and focus rules. They do not interact with a live Codex window.

Run `./tests/plugin.sh` to check marketplace discovery, the cached build, diagnostics, removal and protection of unrelated apps with an isolated Codex profile. This test does not start the helper.

## Activation

In System Settings → Privacy & Security → Accessibility, enable VimMode if macOS requests it. Quit and reopen VimMode if needed. Focus a Codex file editor to enter Normal mode automatically. The helper recognizes text areas and text fields with filename labels, including common extensionless files. Control + Option + V pauses or resumes the current field. It can also manually activate an unrecognized field. Leaving a field resets the override. Check for Vim N before issuing commands.

Click the menu bar item for a diagnostic showing the last focus role or permission problem. It does not include the filename or typed text. The menu bar shows Vim – when idle, N in Normal mode, I in Insert mode, V or VL for visual selection, and : for the save command. A warning indicates missing permission or an unavailable event tap. A question mark means the focused element was not recognized as a text field. To exit use the menu bar item → Quit VimMode. No login item is installed.

## Commands

- Move with h j k l, w b e, 0 $, gg G, 12G, Control+D/U. Counts are capped at 99.
- Enter Insert mode with i a I A o O. Escape returns to Normal.
- Edit with x X dd cc yy p P, dw cw, ciw diw yiw, D C, u and Control+R.
- Select with v or V then move and press y d c or Escape.
- Save with :w and Return or Command+S. Slash opens the native Find panel and ends the session. Refocus the file to resume.
- Unmapped normal keys are consumed. Command and Option shortcuts pass through.

## Limitations

This is a subset implemented with native keyboard shortcuts. Word boundaries, line wrapping, selection edges, indentation and end-of-file behavior follow the host editor. Cut, copy and paste share the system clipboard. Normal mode uses the editor’s existing caret. There is no Vim runtime, plugin loading or vimrc.

## Privacy and removal

The helper uses a process-targeted event tap for com.openai.codex. It compares focus identity, does not read document contents, and does not record or transmit keystrokes. To remove it, quit, revoke its Accessibility permission and move ~/Applications/VimMode.app to Trash. To rebuild, quit the app and run bash build.sh here. Rebuilding may require granting permission again.

Version 1.4 checks application and system focus for the same process. After a click, it can also recognize the focused file textbox enclosing a syntax token. A different text field takes priority over a previous click. The status menu shows the control role or focus error numbers when detection fails. Only an explicit pause or a manual toggle off should show Paused.
