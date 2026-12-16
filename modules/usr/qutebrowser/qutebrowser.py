#!/usr/bin/env python3

from qutebrowser.config.configfiles import ConfigAPI
from qutebrowser.config.config import ConfigContainer

config = config  # type: ConfigAPI # noqa: F821
c = c  # type: ConfigContainer # noqa: F821

# =====================================================================
# 1. GENERAL
# =====================================================================

config.load_autoconfig(False)

c.url.default_page = "about:blank"
c.url.start_pages = ["https://github.com/xevonate"]

c.completion.web_history.max_items = 0
c.completion.open_categories = [
    "searchengines",
    "quickmarks",
    "bookmarks",
]


# =====================================================================
# 2. SEARCH ENGINES
# =====================================================================

c.url.searchengines = {
    "DEFAULT": "https://duckduckgo.com/?q={}",
    "ddg": "https://duckduckgo.com/?q={}",
    "g": "https://www.google.com/search?hl=en&q={}",
    "nw": "https://search.nixos.org/packages?channel=unstable&query={}",
}


# =====================================================================
# 3. APPEARANCE
# =====================================================================

# Tabs and status bar
c.tabs.show = "multiple"
c.tabs.position = "left"
c.tabs.width = "15%"
c.tabs.padding = {
    "top": 6,
    "bottom": 6,
    "left": 10,
    "right": 10,
}

c.statusbar.show = "in-mode"
c.statusbar.padding = {
    "top": 4,
    "bottom": 4,
    "left": 8,
    "right": 8,
}

c.scrolling.bar = "when-searching"

# Fonts
FONT = "11pt JetBrainsMono Nerd Font"

UI_FONTS = [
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
]

for font in UI_FONTS:
    config.set(f"fonts.{font}", FONT)

# Webpage fonts
c.fonts.web.family.standard = "JetBrainsMono Nerd Font"
c.fonts.web.size.default = 16

# Dark mode
c.colors.webpage.darkmode.enabled = True
c.colors.webpage.darkmode.policy.images = "smart"


# =====================================================================
# 4. RENDERING / GPU
# =====================================================================

# QtWebEngine / Chromium arguments.
# Keep GPU-related flags only if they are needed and stable on your GPU.
#
# Removed:
#   ignore-gpu-blocklist
#
# It bypasses Chromium's compatibility blocklist and can expose
# problematic GPU/driver combinations.

c.qt.args = [
    "enable-accelerated-2d-canvas",
    "enable-gpu-rasterization",
    "use-gl=angle",
    "use-angle=gl",
]


# =====================================================================
# 5. PRIVACY / TRACKING PROTECTION
# =====================================================================

# Content blocking
c.content.blocking.method = "both"

c.content.blocking.adblock.lists = [
    "https://easylist.to/easylist/easylist.txt",
    "https://easylist.to/easylist/easyprivacy.txt",
    "https://raw.githubusercontent.com/uBlockOrigin/uAssets/master/filters/filters.txt",
    "https://raw.githubusercontent.com/uBlockOrigin/uAssets/master/filters/privacy.txt",
]

# Cookies
c.content.cookies.store = True
c.content.cookies.accept = "no-3rdparty"

# Explicit cookie exceptions.
# These allow third-party cookies for the listed domains.
# Keep this list as short as practical.

COOKIE_EXCEPTIONS = [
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
]

for pattern in COOKIE_EXCEPTIONS:
    config.set("content.cookies.accept", "all", pattern)

# WebRTC
c.content.webrtc_ip_handling_policy = "default-public-interface-only"

# Canvas fingerprinting mitigation
c.content.canvas_reading = False


# =====================================================================
# 6. DOWNLOADS / FILE PICKER
# =====================================================================

c.downloads.location.directory = "~/Downloads"

c.fileselect.handler = "external"

c.fileselect.single_file.command = [
    "alacritty",
    "-e",
    "nnn",
    "-p",
    "{}",
]

c.fileselect.multiple_files.command = [
    "alacritty",
    "-e",
    "nnn",
    "-p",
    "{}",
]


# =====================================================================
# 7. KEYBINDINGS
# =====================================================================

# Navigation
config.bind("h", "scroll left")
config.bind("j", "scroll down")
config.bind("k", "scroll up")
config.bind("l", "scroll right")

config.bind("J", "scroll-page 0 0.5")
config.bind("K", "scroll-page 0 -0.5")

config.bind("H", "back")
config.bind("L", "forward")

config.bind("gg", "scroll-to-perc 0")
config.bind("G", "scroll-to-perc")

# Tabs
config.bind("<Ctrl-h>", "tab-prev")
config.bind("<Ctrl-l>", "tab-next")
config.bind("<Ctrl-j>", "tab-move +")
config.bind("<Ctrl-k>", "tab-move -")

config.bind("T", "set-cmd-text -s :tab-select")
config.bind("d", "tab-close")

# Opening URLs
config.bind("o", "cmd-set-text -s :open")
config.bind("O", "cmd-set-text -s :open -t")

# Downloads
config.bind("gd", "download")

# Hints
config.bind("f", "hint links")
config.bind("F", "hint links tab")

# Bookmarks
config.bind("bb", "set-cmd-text -s :bookmark-load")
config.bind("ba", "bookmark-add")
config.bind("bB", "set-cmd-text -s :bookmark-load -t")

# Clipboard
config.bind(
    "<Ctrl-Shift-v>",
    "insert-text -- {clipboard}",
    mode="command",
)

config.bind(
    "<Ctrl-Shift-c>",
    "yank selection",
    mode="caret",
)

# Userscripts
config.bind(",p", "spawn --userscript bwp-fill")
config.bind(",P", "cmd-set-text -s :spawn --userscript bwp-fill")

# Exit
config.bind("Q", "quit")


# =====================================================================
# 8. THEME
# =====================================================================

# Status bar
c.colors.statusbar.normal.bg = "#191724"
c.colors.statusbar.normal.fg = "#e0def4"

c.colors.statusbar.command.bg = "#1f1d2e"
c.colors.statusbar.command.fg = "#e0def4"

# Tabs
c.colors.tabs.bar.bg = "#191724"

c.colors.tabs.even.bg = "#191724"
c.colors.tabs.even.fg = "#6e6a86"

c.colors.tabs.odd.bg = "#191724"
c.colors.tabs.odd.fg = "#6e6a86"

c.colors.tabs.selected.even.bg = "#1f1d2e"
c.colors.tabs.selected.even.fg = "#c4a7e7"

c.colors.tabs.selected.odd.bg = "#1f1d2e"
c.colors.tabs.selected.odd.fg = "#c4a7e7"

# Hints
c.colors.hints.bg = "#c4a7e7"
c.colors.hints.fg = "#191724"
c.colors.hints.match.fg = "#31748f"

c.hints.border = "0px solid black"

# Completion
c.colors.completion.fg = "#e0def4"

c.colors.completion.even.bg = "#1f1d2e"
c.colors.completion.odd.bg = "#1f1d2e"

c.colors.completion.category.bg = "#191724"
c.colors.completion.category.fg = "#c4a7e7"

c.colors.completion.item.selected.bg = "#403d52"
c.colors.completion.item.selected.fg = "#e0def4"
