# Look & Feel 0.3.9 — A quieter, clearer Qt check

## About this release

Look & Feel keeps a short block in `~/.config/hypr/hyprland.lua` that tells Qt
applications to follow your Look & Feel theme. Other programs, or you, sometimes
add lines to the end of that file, below the block. Until now, any such line made
the panel show **"Qt · Needs attention"** with the message "Qt integration block
was edited; preserving the Hyprland configuration", even when the line had
nothing to do with Qt, such as a window rule for a mail program. The message
did not say what had changed, which application it was for, or what to do, and
it came back every time.

In 0.3.9 the panel only speaks up when something actually affects your theme:

| What sits below the Look & Feel block | What you see |
|---|---|
| Harmless lines, such as a window rule or a keybinding | **Nothing.** The lines are left alone and your Qt theme keeps working. |
| A line that sets `QT_QPA_PLATFORMTHEME` | **"Your Qt theme is overridden."** It says when the line was added, which application it is for (when its window rules name one), the value it sets, and the line itself. Because a later line wins, Qt applications stop following your theme. The message tells you to remove that line or move it above the Look & Feel block, then sign out and back in. **Got it** hides the message until those lines change. |
| Harmless lines, while Look & Feel needs to change its own block (for example after a Qt update) | **"Move the lines, then click APPLY CHANGES."** It names the application and quotes the first line. Look & Feel never rewrites lines it did not write. |
| Look & Feel's own lines inside the block were edited | The same "block was edited" message as before. |

The application is named from the `.desktop` launchers installed on your
system: a window rule's class is matched against each launcher's file name and
`StartupWMClass`, so this works for any application, not only the one that
prompted this change. Shown lines are limited to printable characters and cut at
120 characters.

**Got it** is remembered in Look & Feel's own state folder
(`~/.local/state/omarchy-look-and-feel/seen-notices.json`). It stores only a
fingerprint of the lines, never the lines themselves.

### Also in this release

These were published to the Marketplace with 0.3.8 (#18019) and appear here
in a GitHub release for the first time:

- **Interrupted boot-artwork changes stay recoverable with Omarchy's native
  splash.** **Recover boot artwork** stays available for a pending change, and
  the privileged helper still decides from the saved journal.
- **Qt 6.12:** the panel names `Commons.Color` in full, as Qt 6.12 requires.

## Updating

Update the plugin and restart the Omarchy shell, or close and reopen the
panel. Nothing else needs to change. If the old "Qt integration block was
edited" message was showing only because of harmless lines, it goes away.

## Verification

45 of 46 test programs in `tests/` pass on the release working tree (39 Python,
6 JavaScript). The new `check_qt_foreign_lines.py` covers each row of the table
above in a throwaway home folder with a made-up application. It also checks that
**Got it** hides the message, that a changed line brings it back, that control
characters are stripped, and that an invalid fingerprint is refused. The one
program not run is `check_wayland_clipboard.py`, the live-session harness that
needs `--runtime-dir`, as in 0.3.8. `qmllint Panel.qml` reports no errors.

Live check: on the owner's desktop, a read-only run against the real
`hyprland.lua` (which has an OmaClient window rule below the block) gave no
message and no write. The override message has not yet been seen live; it is
covered by the test above.
