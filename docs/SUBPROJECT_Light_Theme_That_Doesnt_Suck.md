# Subproject to start later: Light_Theme_That_Doesn't_Suck

Noted 2026-12-06. Not started.

## Goal

A light theme that is as pleasant and lively as the dark themes, without
having to change every application, command output or shell autocomplete
each time the theme changes.

## Owner's rule

"We shouldn't have to change every application/output/autocomplete when we
change themes." Any solution has to work at theme level, or be a one-time
change that makes apps follow whatever theme is active. It must not be a set
of per-theme, per-app patches.

## What was found on 2026-12-06

The owner tried Dracula Pro Alucard, a green-tinted copy of it (20% and 25%
of Alucard green `#14710a` over white), and Catppuccin Latte. Every change
was reverted and the trial files were deleted.

- Light themes look plain: readable, but "not very interesting in the way
  dark themes are".
- **OmaClient** was the only app that looked good under a light theme. It
  uses the accent colours in many places (unread senders, counters,
  selection, the active tab, toolbar icons, the progress bar).
- **Flea** uses mostly the background and text colours, so it looks grey and
  calm on a light theme.
- **Chrome:** only the frame (tabs and toolbar, through GTK) follows the
  theme. Web pages keep their own colours, apart from sites that provide
  light and dark versions.
- **Terminal output turns mostly black**, because:
  - Ghostty's `minimum-contrast = 4.5` (in `~/.config/ghostty/config` and in
    the plugin-managed `look-and-feel-font.conf`, which the plugin keeps at
    4.5 or higher in `global_font_actions.py`) darkens any text colour that is
    too faint;
  - fish's colours are fixed Van Helsing (dark) values set with `set -U` in
    `~/.config/fish/config.fish` and
    `~/.config/fish/conf.d/fish_frozen_theme.fish`, so typed text and
    autosuggestions can look the same;
  - `BAT_THEME Dracula` is a dark theme, so bat's highlighting goes black;
  - the fastfetch colour dots (`~/.config/fastfetch/config.jsonc`) use
    `\e[38m` and `\e[37m`, which are dark under any light theme.
- What fixed the terminal during the trial (since reverted): fish 4.9 theme
  files with `[light]`/`[dark]` sections, which fish chooses automatically
  (`fish_terminal_color_theme` reported `light` in Ghostty); `BAT_THEME=auto`
  with `BAT_THEME_LIGHT=ansi`; and Ghostty minimum contrast 2.5.
- Plugin limitation: APPLY CHANGES and the 15-second repair compare theme
  names only, so a theme whose colours are edited under the same name is not
  regenerated.

## Questions to start with

1. Can the terminal apps follow the active theme in one place, for example
   through palette names or `[light]`/`[dark]` variants, so that no theme
   needs per-app fixes, while keeping the owner's Van Helsing look on dark
   themes?
2. What makes a light theme feel lively? Accent use, tinted surfaces,
   coloured selection? OmaClient is the reference to study.
3. Should this be a new light theme, a plugin feature, or both?
