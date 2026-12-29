# Qtile Configuration

A Qtile Wayland desktop configuration for Artix Linux with OpenRC.

*Author: Radley E. Sidwell-Lewis*

## Dependencies

**Window manager and Wayland:**

```bash
sudo pacman -S qtile xorg-xwayland alacritty
```

**Launcher and utilities:**

```bash
sudo pacman -S rofi rofi-calc rofi-emoji cliphist wtype mako libnotify brightnessctl playerctl grim slurp wl-clipboard
```

**Audio:**

```bash
sudo pacman -S pipewire pipewire-pulse wireplumber
```

**Display and idle:**

```bash
sudo pacman -S kanshi swayidle swaylock swaybg gammastep
```

**Desktop services (portals, keyring, admin prompts, file manager):**

```bash
sudo pacman -S xdg-desktop-portal xdg-desktop-portal-wlr xdg-desktop-portal-gtk gnome-keyring lxqt-policykit thunar thunar-volman gvfs udisks2
```

**Bluetooth:**

```bash
paru -S bluetuith
```

**Touchpad gestures (3-finger swipe between groups):**

```bash
paru -S libinput-gestures
```

**Fonts:**

```bash
sudo pacman -S ttf-mononoki-nerd ttf-jetbrains-mono-nerd
```

The bar uses Mononoki; rofi, mako and alacritty use JetBrains Mono.

**Python dependencies:**

```bash
sudo pacman -S python-psutil python-dbus-fast
```

---

## System setup (outside this repo)

On a fresh install, `scripts/bootstrap.sh` does all of this (packages, the files below,
services, GTK theme). Run it without arguments for a dry run, then with `--apply`:

```bash
sh ~/.config/qtile/scripts/bootstrap.sh          # show what it would do
sh ~/.config/qtile/scripts/bootstrap.sh --apply  # do it
```

**Suspend must use s2idle.** `scripts/sleep.sh` suspends via `loginctl suspend`, but
S3 ("deep") resume is broken on the ThinkPad T480 with Libreboot 26.01 (black or frozen
screen; fixed in Libreboot 26.11). Make elogind use s2idle instead:

```bash
printf '[Sleep]\nSuspendState=freeze\n' | sudo tee /etc/elogind/sleep.conf.d/20-s2idle.conf
```

Without this file, idle suspend falls back to S3 and the laptop won't wake properly.

**No suspend while docked.** With an external monitor connected, idle and the power
menu's "Sleep" only lock (`scripts/is-docked.sh`). On waking, the monitor reconnects and
qtile 0.37.1 never gives the keyboard back to the lock screen, so it can't be unlocked.
The low-battery suspend at 3% still applies.

**Lock wallpaper** is set in `~/.config/swaylock/config` (`image=`), so every swaylock
call (idle, before sleep, power menu, low battery) uses it without passing `-i`.

**Log in with "Qtile (Wayland, D-Bus)".** `/usr/share/wayland-sessions/qtile-dbus.desktop` runs
`dbus-run-session qtile start -b wayland`, giving qtile and everything it starts one
session bus. The stock "Qtile" session has none, so notifications, media keys etc. only
work by luck (via X11 autolaunch) and break for anything started outside it.

**USB-C / Thunderbolt (T480):** the Thunderbolt controller isn't working, so a USB-C
monitor gives a picture but its USB ports don't reach the laptop. Plug keyboards etc.
into the laptop directly. (Fix: reflash the Thunderbolt chip, see Libreboot's
`t480_thunderbolt_fix` docs.)

---

## Themes

Two colour themes, **melange** (default) and **electric**, cover the bar, rofi, mako and
the wallpaper. Switch with:

```bash
sh ~/.config/qtile/scripts/theme.sh            # toggle (or Super + Shift + t)
sh ~/.config/qtile/scripts/theme.sh electric   # or pick one
```

Palettes live in `assets/constants.py`, `assets/graphics/<theme>/` (the bar graphics have
their colours baked in), `assets/wallpapers/<theme>.jpg`, `~/.config/rofi/palettes/` and
`~/.config/mako/themes/`. The active theme is kept in `~/.config/qtile/theme`, and the
script links rofi's `palette.rasi` and mako's `theme` to it (all gitignored). Terminal
tools (alacritty, tmux, nvim) stay melange; swaylock keeps its own colours.

---

## Checking changes

After editing, validate the config before reloading (`Super + Ctrl + r`):

```bash
sh ~/.config/qtile/scripts/check.sh
```

This runs `qtile check`, a Python syntax check, a full import of the config (via the
cheatsheet) and `sh -n` on the shell scripts. It catches "config won't load" mistakes,
but not runtime behaviour: locking, suspend and monitor hotplug still need a real test.

Runtime errors (e.g. a crashing hook) only show up in the log:

```bash
grep -A8 ERROR ~/.local/share/qtile/qtile.log | tail -40
```

---

## Keybindings

A cheatsheet can be generated from `config.py` with `python scripts/cheatsheet.py`.

### Rofi / Launchers

| Shortcut | Action |
|----------|--------|
| `Super + Space` | Apps / window switcher (combi) |
| `Super + w` | Window switcher |
| `Super + c` | Calculator |
| `Super + Shift + f` | File browser |
| `Super + Shift + r` | Run command |
| `Super + Escape` | Power menu |
| `Super + Shift + t` | Toggle colour theme (electric / melange) |
| `Super + p` | Performance profile |
| `Super + a` | Audio output |
| `Super + i` | Microphone input |
| `Super + n` | WiFi manager |
| `Super + b` | Bluetooth manager |
| `Super + r` | Screen / mic recorder |
| `Super + v` | Clipboard history |
| `Super + .` | Emoji picker |
| `Super + /` | Keybinding cheatsheet |

### Applications

| Shortcut | Action |
|----------|--------|
| `Super + Return` | Terminal (alacritty) |
| `Print` | Screenshot (saved and copied to clipboard) |
| `XF86Favorites` | Brave browser |

### Navigation

| Shortcut | Action |
|----------|--------|
| `Super + h` | Focus left |
| `Super + l` | Focus right |
| `Super + j` | Focus down |
| `Super + k` | Focus up |
| `Super + Tab` | Cycle windows forward |
| `Super + Shift + Tab` | Cycle windows backward |

### Window Management

| Shortcut | Action |
|----------|--------|
| `Super + Shift + h` | Move window left |
| `Super + Shift + l` | Move window right |
| `Super + Shift + j` | Move window down |
| `Super + Shift + k` | Move window up |
| `Super + =` | Grow window |
| `Super + -` | Shrink window |
| `Super + u` | Reset window size |
| `Super + Shift + n` | Normalise layout |
| `Super + o` | Maximise window |
| `Super + q` | Kill window |
| `Super + f` | Toggle floating |
| `Super + z` | Toggle fullscreen |
| `Super + d` | Toggle layout |

### Groups / Workspaces

| Shortcut | Action |
|----------|--------|
| `Super + 1-5` | Switch to group |
| `Super + Shift + 1-5` | Move window to group |
| `Super + Alt + Left / h` | Previous group |
| `Super + Alt + Right / l` | Next group |
| `Super + Alt + Shift + Left / h` | Move window to previous group |
| `Super + Alt + Shift + Right / l` | Move window to next group |

### Media Keys

| Shortcut | Action |
|----------|--------|
| `XF86AudioRaiseVolume` | Volume up |
| `XF86AudioLowerVolume` | Volume down |
| `XF86AudioMute` | Toggle mute |
| `XF86AudioMicMute` | Toggle mic mute |
| `XF86AudioPlay` / `XF86AudioPause` | Play/pause media (playerctl) |
| `XF86AudioNext` / `XF86AudioPrev` | Next / previous track |
| `XF86AudioStop` | Stop media |
| `XF86MonBrightnessUp` | Brightness up |
| `XF86MonBrightnessDown` | Brightness down |
| `XF86Go` | Unblock Bluetooth |
| `Cancel` | Block Bluetooth |

### Notifications

| Shortcut | Action |
|----------|--------|
| `Super + x` | Dismiss notification |
| `Super + Shift + x` | Dismiss all notifications |
| ``Super + ` `` | Restore last dismissed notification |

### System

| Shortcut | Action |
|----------|--------|
| `Super + Ctrl + r` | Reload config |
| `Ctrl + Alt + F1-F7` | Switch VT |

### Mouse

| Shortcut | Action |
|----------|--------|
| `Super + Left click drag` | Move floating window |
| `Super + Right click drag` | Resize floating window |
| `Super + Middle click` | Bring window to front |
| `Back side button` | Previous group |
| `Forward side button` | Next group (side buttons no longer reach apps) |
