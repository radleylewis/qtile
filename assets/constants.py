import os

FONT_TYPE = "Mononoki Nerd Font Bold"

_ASSETS = os.path.dirname(os.path.abspath(__file__))

# Active theme, written by scripts/theme.sh (gitignored; melange if missing or unknown).
_THEME_FILE = os.path.join(os.path.dirname(_ASSETS), "theme")
PALETTES = {
    "electric": {
        "GREY": "#696969",
        "GOLD": "#e2c779",
        "HIGHLIGHT": "#00BFFF",
        "CAP": "#00BFFF",  # bar end caps (logo, clock)
        "CAP_TEXT": "#000000",
        "GROUP_OCCUPIED": "#e2c779",
        "BRIGHT_GREEN": "#7ee787",
        "BACKGROUND": "#1b1e37",
        "BACKGROUND_LIGHT": "#f48077",
        "DARKER_BACKGROUND": "#030b1e",
        "WHITE": "#e1e1e2",
        "WARNING": "#f6719b",
        "PURPLE": "#c792ea",
    },
    "melange": {
        "GREY": "#867462",
        "GOLD": "#e49b5d",
        "HIGHLIGHT": "#EBC06D",
        "CAP": "#34302C",
        "CAP_TEXT": "#EBC06D",
        "GROUP_OCCUPIED": "#ece1d7",
        "BRIGHT_GREEN": "#85b695",
        "BACKGROUND": "#292522",
        "BACKGROUND_LIGHT": "#f48077",
        "DARKER_BACKGROUND": "#201c19",
        "WHITE": "#ece1d7",
        "WARNING": "#d47766",
        "PURPLE": "#cf9bc2",
    },
}

try:
    with open(_THEME_FILE) as f:
        THEME = f.read().strip()
except OSError:
    THEME = "melange"
if THEME not in PALETTES:
    THEME = "melange"

# Bar graphics (dividers, icons) have their colours baked in: one set per theme.
GRAPHICS_DIR = os.path.join(_ASSETS, "graphics", THEME)

Colours = type("Colours", (), PALETTES[THEME])
