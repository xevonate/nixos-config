#!/usr/bin/env python3
import os
from qutebrowser.config.configfiles import ConfigAPI
from qutebrowser.config.config import ConfigContainer

config = config  # type: ConfigAPI
c = c  # type: ConfigContainer

# ===================================================================
# Base configuration (sleek & minimalist)
# ===================================================================
config.load_autoconfig(False)

c.url.default_page = "about:blank"
c.url.start_pages = ["https://github.com/xevonate"]

# Search engines (DDG as default)
c.url.searchengines = {
    "DEFAULT": "https://duckduckgo.com/?q={}",
    "ddg": "https://duckduckgo.com/?q={}",
    "g": "https://www.google.com/search?hl=en&q={}",
    "nw": "https://search.nixos.org/packages?channel=unstable&query={}",
}

# UI tweaks
c.scrolling.bar = "when-searching"
c.statusbar.show = "in-mode"
c.tabs.show = "multiple"
c.tabs.position = "left"
c.tabs.width = "15%"
c.tabs.padding = {"top": 6, "bottom": 6, "left": 10, "right": 10}
c.statusbar.padding = {"top": 4, "bottom": 4, "left": 8, "right": 8}

# File picker
c.fileselect.handler = "external"
c.fileselect.single_file.command = ["alacritty", "-e", "nnn", "-p", "{}"]
c.fileselect.multiple_files.command = ["alacritty", "-e", "nnn", "-p", "{}"]

# ===================================================================
# Fonts
# ===================================================================
# c.fonts.default_family / c.fonts.default_size do not exist as
# config keys (removed in the config refactor). Each UI element has
# its own font key instead, so we set them all from one variable.
# Note: "fonts.tabs" was also split into "fonts.tabs.selected" and
# "fonts.tabs.unselected" and must be set separately.
_font = "11pt JetBrainsMono Nerd Font"
for _opt in [
    "completion.entry",
    "completion.category",
    "contextmenu",
    "debug_console",
    "downloads",
    "hints",
    "keyhint",
    "messages.error",
    "messages.info",
    "messages.warning",
    "prompts",
    "statusbar",
    "tabs.selected",
    "tabs.unselected",
]:
    config.set(f"fonts.{_opt}", _font)

# Webpage fonts (separate, unrelated setting path)
c.fonts.web.family.standard = "JetBrainsMono Nerd Font"
c.fonts.web.size.default = 16

# ===================================================================
# Rendering / GPU
# ===================================================================
# Chromium/QtWebEngine flags. qutebrowser adds the "--" prefix
# itself before passing these via --webEngineArgs, so values here
# must NOT include it (a leading "--" here produces a broken
# "----flag" that fails to parse and aborts config loading).
#
# On Linux with Qt6 + Ozone, "--use-gl=desktop" is not a supported
# implementation (only ANGLE or disabled GL are allowed) and
# causes a hard crash: "CRITICAL: --use-gl=desktop is not
# supported with the current configuration." The correct way to
# force OpenGL without Vulkan here is ANGLE with the "gl" backend.
c.qt.args = [
    "enable-accelerated-2d-canvas",
    "enable-gpu-rasterization",
    "use-gl=angle",
    "use-angle=gl",  # force ANGLE's OpenGL backend (no Vulkan)
    "ignore-gpu-blocklist",
]

# Force OpenGL for the Qt Quick/QSG backend (qutebrowser's own UI),
# independent from the Chromium flags above. This must be set as an
# environment variable before Qt initializes; config.py runs too
# late for this to be guaranteed, so also export QSG_RHI_BACKEND=opengl
# in the environment that launches qutebrowser (e.g. via a NixOS
# wrapper or systemd Environment=) for a reliable effect.
os.environ.setdefault("QSG_RHI_BACKEND", "opengl")

# Built-in dark mode for web pages. "colors.webpage.mode" does not
# exist as an option; the dark-mode filter is toggled via
# colors.webpage.darkmode.enabled instead.
c.colors.webpage.darkmode.policy.images = "smart"
c.colors.webpage.darkmode.enabled = True

# ===================================================================
# Keybindings
# ===================================================================

config.bind("h", "scroll left")
config.bind("j", "scroll down")
config.bind("k", "scroll up")
config.bind("l", "scroll right")

config.bind("J", "scroll-page 0 0.5")
config.bind("K", "scroll-page 0 -0.5")
config.bind("H", "back")
config.bind("L", "forward")

config.bind("<Ctrl-h>", "tab-prev")
config.bind("<Ctrl-l>", "tab-next")
config.bind("<Ctrl-j>", "tab-move +")
config.bind("<Ctrl-k>", "tab-move -")

config.bind("gg", "scroll-to-perc 0")
config.bind("G", "scroll-to-perc")

config.bind("gd", "download")

config.bind("f", "hint links")
config.bind("F", "hint links tab")

config.bind("bb", "set-cmd-text -s :bookmark-load")
config.bind("ba", "bookmark-add")
config.bind("bB", "set-cmd-text -s :bookmark-load -t")

config.bind("T", "set-cmd-text -s :tab-select")
config.bind("d", "tab-close")  # nadpisuje domyślne 'd' (download) — patrz gd wyżej
config.bind("o", "cmd-set-text -s :open")
config.bind("O", "cmd-set-text -s :open -t")

config.bind("<Ctrl-Shift-v>", "insert-text -- {clipboard}", mode="command")
config.bind("<Ctrl-Shift-c>", "yank selection", mode="caret")

config.bind("Q", "quit")

# ===================================================================
# Theme colors
# ===================================================================
# Statusbar
c.colors.statusbar.normal.bg = "#191724"
c.colors.statusbar.normal.fg = "#e0def4"
c.colors.statusbar.command.bg = "#1f1d2e"
c.colors.statusbar.command.fg = "#e0def4"

# Tabs (even/odd split)
c.colors.tabs.bar.bg = "#191724"
c.colors.tabs.even.bg = "#191724"
c.colors.tabs.even.fg = "#6e6a86"
c.colors.tabs.odd.bg = "#191724"
c.colors.tabs.odd.fg = "#6e6a86"
c.colors.tabs.selected.even.bg = "#1f1d2e"
c.colors.tabs.selected.even.fg = "#c4a7e7"
c.colors.tabs.selected.odd.bg = "#1f1d2e"
c.colors.tabs.selected.odd.fg = "#c4a7e7"

# Hint mode ('f')
c.colors.hints.bg = "#c4a7e7"
c.colors.hints.fg = "#191724"
c.colors.hints.match.fg = "#31748f"
c.hints.border = "0px solid black"

# Command completion menu
c.colors.completion.fg = "#e0def4"
c.colors.completion.even.bg = "#1f1d2e"
c.colors.completion.odd.bg = "#1f1d2e"
c.colors.completion.category.bg = "#191724"
c.colors.completion.category.fg = "#c4a7e7"
c.colors.completion.item.selected.bg = "#403d52"
c.colors.completion.item.selected.fg = "#e0def4"

# ===================================================================
# Privacy
# ===================================================================

c.content.blocking.method = "both"
c.content.blocking.adblock.lists = [
    "https://easylist.to/easylist/easylist.txt",
    "https://easylist.to/easylist/easyprivacy.txt",
    "https://raw.githubusercontent.com/uBlockOrigin/uAssets/master/filters/filters.txt",
    "https://raw.githubusercontent.com/uBlockOrigin/uAssets/master/filters/privacy.txt",
]

c.content.cookies.store = False
c.content.cookies.accept = "no-3rdparty"
c.content.webrtc_ip_handling_policy = "default-public-interface-only"
c.content.canvas_reading = False  # may cause problems with captcha

for pattern in [
    "https://*.facebook.com",
    "https://*.fbcdn.net",
    "https://*.messenger.com",
    "https://claude.ai",
    "https://*.claude.ai",
    "https://*.anthropic.com",
    "https://github.com",
    "https://*.github.com",
    "https://*.githubusercontent.com",
    "https://*.proton.me",
    "https://*.protonmail.com",
    "https://*.protonmail.ch",
    "https://mail.google.com",
    "https://accounts.google.com",
    "https://*.google.com",
]:
    config.set("content.cookies.accept", "all", pattern)

c.completion.web_history.max_items = 0
c.completion.open_categories = ["searchengines", "quickmarks", "bookmarks"]

config.bind(",p", "spawn --userscript bwp-fill")
config.bind(",P", "cmd-set-text -s :spawn --userscript bwp-fill")
