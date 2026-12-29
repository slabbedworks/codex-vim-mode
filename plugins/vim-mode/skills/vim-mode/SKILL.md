---
name: vim-mode
description: Set up, start, diagnose or remove the experimental VimMode macOS helper for Vim-style keys in the Codex desktop file editor. Use for VimMode requests, not terminal Vim or Neovim configuration.
---

Resolve the plugin root as two directories above this SKILL.md's directory. Run scripts with Bash using absolute paths from that root. Use the user's Mac and default destination, without sudo. Installing the plugin makes this skill available. The native helper runs separately.

- For status, troubleshooting or an unspecified request, run `bash "$root/scripts/diagnose.sh"`. This does not launch or reinstall anything. Report missing developer tools, a different app identity or a stopped process accurately.
- For installation, run diagnostics first. If absent, run `bash "$root/scripts/install.sh"`, then `bash "$root/scripts/start.sh"` unless the user wants installation only. For an existing matching build, start it without rebuilding unless an update was requested. Updates require quitting the helper first. A rebuild may invalidate Accessibility permission.
- For start, run `bash "$root/scripts/start.sh"`. The newly launched helper reports its own permission state. An already running helper reports permission and focus in its menu. Never infer authorization from the shell or from a passing build.
- For removal of the helper, run `bash "$root/scripts/uninstall.sh"` after the helper has quit. The script moves only the matching bundle to Trash. Explain how to remove its Accessibility entry. Plugin removal is separate.
- If a different app is at the destination, leave it untouched. Explain the conflict and let the user decide whether to keep or move it.

For a permission warning, direct the user to System Settings → Privacy & Security → Accessibility for ~/Applications/VimMode.app. They control the grant. If a rebuilt app is already listed but reports permission required, remove and re-add it.

For a live check, use a disposable text file. Focus the text and look for Vim N. Press i for Insert, then Escape to return to Normal. Control + Option + V toggles the focused field. Vim – means idle, Vim ? means the helper could not identify a text field, and Vim ⚠ means a permission or event-tap issue. If detection fails, ask for the first line of the VimMode menu. Never test edits in the user's working files. Distinguish automated tests from verified live behavior.
