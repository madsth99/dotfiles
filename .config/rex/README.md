# Rex

`init.lua` holds the key bindings migrated from tmux. The theme source file
lives in `themes/Catppuccin Frappe`.

Rex stores appearance settings in its app preferences, not in files, so these
must be set by hand on a new machine:

1. Settings > General > Client Info: turn on Remote Control.
2. Import the theme: `rex do client.theme.import path="$HOME/.config/rex/themes/Catppuccin Frappe"`
3. Font size 14: Settings > Terminal > Typography.
4. Settings > Developer: turn on Developer Mode, then enable the Advanced
   appearance experimental feature.
5. Settings > Interface > Override Window Appearance: Window transparency 40,
   Background blur 50. Turn off "Use system appearance when inactive", or the
   theme reverts to the system look whenever another app has focus.

Remote Control and Developer Mode can be turned off afterwards, but the
transparency and blur settings stay visible only while Developer Mode is on.
