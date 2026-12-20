-- https://www.superlogical.com/rex/docs/customize/config.md
-- Check: rex config check · Reload: rex config reload (or prefix+r)
-- List loaded bindings: rex keymap
--
-- Shared with herdr and tmux: prefix C-a; prefix+h/j/k/l focus panes;
-- prefix+H/J/K/L resize; prefix+| and prefix+- split; prefix+c new tab;
-- prefix+C-l clear. Ctrl+h/j/k/l stays free for Neovim splits.
-- Rex's own Cmd shortcuts stay as they are; nothing here adds one.
--
-- Fonts, themes, the Option key and clipboard access are app settings, not
-- config: see the README.

local prefix = "ctrl+a"

local function bind(key, action, args)
  rex.bind(prefix .. ">" .. key, action, args)
end

-- Send the prefix to the program (tmux: bind C-a send-prefix)
bind("ctrl+a", "pane.send_key", { key = "ctrl+a" })

-- Focus panes
bind("h", "pane.focus", { direction = "left" })
bind("j", "pane.focus", { direction = "down" })
bind("k", "pane.focus", { direction = "up" })
bind("l", "pane.focus", { direction = "right" })

-- Resize panes. Rex sequences don't repeat like tmux's bind -r: press the
-- prefix again for each step, as in herdr. amount is a percent of the split.
bind("shift+h", "pane.resize", { direction = "left", amount = 5 })
bind("shift+j", "pane.resize", { direction = "down", amount = 5 })
bind("shift+k", "pane.resize", { direction = "up", amount = 5 })
bind("shift+l", "pane.resize", { direction = "right", amount = 5 })

-- Split side by side (|) or one above the other (-). Keys are written
-- unshifted, so | is shift + the physical backslash key.
bind("shift+[Backslash]", "pane.split", { direction = "right" })
bind("[Minus]", "pane.split", { direction = "down" })

-- tmux defaults that Rex has equivalents for
bind("c", "client.tab.new")
bind("x", "pane.close")
bind("z", "pane.zoom")
bind("[BracketLeft]", "pane.copy_mode.enter")

-- Clear the pane. The shell redraws on Ctrl+L; Rex has no key action that
-- also clears the scrollback, as tmux's clear-history does.
bind("ctrl+l", "pane.send_key", { key = "ctrl+l" })

-- Reload this file (tmux: prefix+r)
bind("r", "client.config.reload")
