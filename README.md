FloaX - Floating panes in Tmux!
============

![image](./img/floaxv3.png)

## Install 💻

Tmux version 3.3 or newer is required to use this plugin.

Add this to your `.tmux.conf` and run `<prefix>+I` for TPM to install the plugin.
```conf
set -g @plugin 'omerxx/tmux-floax'
```

## Using the internal menu 📃
The menu (set with `@floax-bind-menu` and defaults to `<prefix>+P`) will appear when running a floating pane.
When triggered from a non floating window, the only option currently is to pop the window out to the floating pane.
Unless disabled, the same keys are also bound to the root table (can be used without Tmux prefix) only when using the floating pane.
The options are also listed in the title (unless it was configured differently).
Standard menu options (followed by their hotkey):
- Size down (-): Decrease overall size
- Size up (+): Increase overall size
- Fullscreen: Toggles the pane to 100% of the screen's space
- Reset: Sets the pane's size back to the default settings
- Embed: sends the floating panes window to the working space under it

## Configure ⚙️

The default binding for this plugin is `<prefix>+p` (and `<prefix>+P` for the internal menu)
You can change it by adding this line with your desired key:

```bash
set -g @floax-bind '<mykey>'
```

### Root Binding

If you want to toggle floax without `<prefix>` (e.g. `Alt+p`), you can do so by prepending `-n`:

```bash
# M- means "hold Meta/Alt"
set -g @floax-bind '-n M-p'
```

### Additional configuration options:

```bash
# Setting the main key to toggle the floating pane on and off
set -g @floax-bind '<my-key>'

# When the pane is toggled, using this bind pops a menu with additional options
# such as resize, fullscreen, resetting to defaults and more.
set -g @floax-bind-menu 'P'

# The default width and height of the floating pane
set -g @floax-width '80%'
set -g @floax-height '80%'

# The border color can be changed, these are the colors supported by Tmux:
# black, red, green, yellow, blue, magenta, cyan, white for the standard
# terminal colors; brightred, brightyellow and so on for the bright variants;
# colour0/color0 to colour255/color255 for the colors from the 256-color
# palette; default for the default color; or a hexadecimal RGB color such as #882244.
set -g @floax-border-color 'magenta'

# The text color can also be changed, by default it's blue 
# to distinguish from the main window
# Optional colors are as shown above in @floax-border-color
set -g @floax-text-color 'blue'

# By default when floax sees a change in session path 
# it'll change the floating pane's path
# You can disable this by setting it to false
# You could also "cd -" when the pane is toggled to go back
set -g @floax-change-path 'true'

# When @floax-change-path is true, floax sends a `cd <path>` to the floating
# pane's shell. If a TUI (nvim, lazygit, htop, ...) is in the foreground of
# that pane, those keys would be interpreted by the TUI instead — usually
# breaking it. Floax therefore only sends `cd` when the pane's foreground
# process matches one of the known shell commands below. Override the list
# to add other shells (e.g. nushell, xonsh):
set -g @floax-shell-commands 'zsh bash fish sh dash ksh'

# The default session name of the floating pane is 'scratch'
# You can modify the session name with this option:
set -g @floax-session-name 'some-other-session-name'

# Override the popup title with a static string. By default floax builds
# a dynamic title that lists every keybinding and shows the live auto-cd
# state (on/off, colored). Setting this option replaces the whole title
# with your text — no live state, no toggle hint. Leave unset to keep
# the built-in cheatsheet.
set -g @floax-title 'floax'

# The title cheatsheet starts hidden by default; press C-M-t inside the
# popup to show or hide it. Set to 'true' to start with the cheatsheet
# visible.
set -g @floax-title-visible 'false'

# Use ASCII glyphs instead of Nerdfont icons in the cheatsheet. Useful
# when your terminal font does not have Nerdfont coverage. Standard
# unicode arrows (← ↓ ↑ →) are kept either way.
set -g @floax-title-ascii 'false'

# Toggle whether opening floax sends `cd <path>` into the popup shell.
# Flips FLOAX_CHANGE_PATH at runtime; the title's auto-cd indicator
# updates immediately.
set -g @floax-bind-toggle-autocd 'C-M-a'

# Toggle the title cheatsheet between the slim hint and the full
# keybinding list.
set -g @floax-bind-toggle-title 'C-M-t'

# Snap-to-edge bindings, only active while the floating pane is open.
# Each binding re-opens the popup at half size, anchored to one edge
# of the screen, so you can peek at the context underneath. The chosen
# edge is remembered, so closing and reopening returns to the same
# layout; the center binding explicitly resets to the default geometry.
set -g @floax-bind-snap-left   'C-M-h'
set -g @floax-bind-snap-down   'C-M-j'
set -g @floax-bind-snap-up     'C-M-k'
set -g @floax-bind-snap-right  'C-M-l'
# Center resets the popup to its default geometry (@floax-width x @floax-height).
set -g @floax-bind-snap-center 'C-M-c'
```

## Known issues 🐞
- ~Sizing too much down will break the script~

## Contributors 🙌

<a href="https://github.com/omerxx/tmux-floax/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=omerxx/tmux-floax" />
</a>

Made with [contrib.rocks](https://contrib.rocks).
