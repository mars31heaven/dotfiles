# Sway Cheatsheet (PC and Laptop)

**`$mod` = Super.** Terminal `foot` · Launcher `fuzzel` · Browser `qutebrowser`
Keyboard: Brazilian ABNT2, `Caps Lock` = `Esc`, repeat delay 300 ms, rate 50/s.
Sections 1 to 7 apply to both machines. Section 8 lists the differences.

# Shared

## 1. Apps and launchers

| Key | Action |
|---|---|
| `$mod+d` | Launcher (fuzzel) |
| `$mod+w` | qutebrowser |
| `$mod+Shift+w` | Waterfox |
| `$mod+Shift+Enter` | Floating foot (800x500, centered) |
| `$mod+p` | fuzzpass (password menu) |
| `$mod+Shift+r` | fuzzrec (recording menu) |
| `$mod+F12` | itoggle (idle management on/off) |
| `$mod+v` | Clipboard history (cliphist, then fuzzel) |
| `$mod+Shift+Backspace` | Power menu (`fuzzpowerpc` or `fuzzpowerlaptop`) |
| `$mod+c` | Date / time / weather popup (400x500, floating) |
| `$mod+Ctrl+c` | Full weather popup (1200x1000, floating) |

## 2. Persistent tmux workspace

A foot window running `tmuxattach` starts at login and is assigned to **workspace 1**. Closing it does not lose state, because `tmuxgo` reopens foot and reattaches to the session.

| Key | Action |
|---|---|
| `$mod+Enter` | Return to the last active tmux window and pane (`tmuxgo focus`) |
| `$mod+Shift+m` | tmux window: lf |
| `$mod+Shift+e` | tmux window: nvim |
| `$mod+Shift+n` | tmux window: wiki |
| `$mod+Home` | tmux window: htop |
| `$mod+Shift+v` | tmux window: wiremix |
| `$mod+Shift+t` | New Zsh tmux window |
| `$mod+Ctrl+t` | Independent tmux session in its own foot window (`tmuxnew`) |

## 3. Windows and focus

| Key | Action |
|---|---|
| `$mod+h/j/k/l` or arrows | Focus left / down / up / right |
| `$mod+Shift+h/j/k/l` or arrows | Move window |
| `$mod+f` | Fullscreen |
| `$mod+Shift+Space` | Toggle floating |
| `$mod+Space` | Switch focus between tiling and floating |
| `$mod+a` | Focus parent container |
| `$mod+Shift+q` | Close window |
| `$mod+Shift+minus` | Send to scratchpad |
| `$mod+minus` | Show or hide the scratchpad |
| `$mod` + left drag | Move a floating window |
| `$mod` + right drag | Resize a window |

`autotiling --limit 2` alternates splits, so each container holds at most two windows before it splits again.

### Resize mode: `$mod+r`
| Key | Action |
|---|---|
| `h` / `Left` | Shrink width by 10 px |
| `l` / `Right` | Grow width by 10 px |
| `k` / `Up` | Shrink height by 10 px |
| `j` / `Down` | Grow height by 10 px |
| `Enter` / `Esc` | Leave resize mode |

## 4. Workspaces

| Key | Action |
|---|---|
| `$mod+1..6` | Go to workspace (7 to 9 exist on the PC only) |
| `$mod+Shift+1..6` | Move window to workspace |
| `$mod+i` / `$mod+o` | Previous / next workspace |
| `$mod+Shift+i` / `$mod+Shift+o` | Move window to previous / next workspace |
| `$mod+Tab` | Back and forth between the last two workspaces |

## 5. Media, audio and screenshots

| Key | Action |
|---|---|
| `XF86AudioMute` | Toggle output mute |
| `XF86AudioLowerVolume` / `RaiseVolume` | Volume -2% / +2% |
| `XF86AudioMicMute` | Toggle microphone mute |
| `XF86AudioPlay` / `Pause` | Play / pause (playerctl) |
| `XF86AudioPrev` / `Next` / `Stop` | Previous / next / stop |
| `XF86MonBrightnessDown` / `Up` | Brightness -2% / +2% (brightnessctl) |
| `Print` | Full-screen screenshot, saved to a file |
| `Shift+Print` | Region screenshot, saved to a file |
| `Shift+Ctrl+Print` | Region screenshot to the clipboard |
| `$mod+Print` | Region, opened in swappy for annotation |

Media keys also work on the lock screen (`--locked`).

## 6. Night light, notifications, session

| Key | Action |
|---|---|
| `$mod+F4` | Start wlsunset (4000 K night, 4200 K day) |
| `$mod+Shift+F4` | Stop wlsunset |
| `Ctrl+Space` | Dismiss all notifications (mako) |
| `$mod+Shift+c` | Reload the Sway config |
| `$mod+Shift+End` | Exit Sway (logs out) |

## 7. Shared automatic behaviour

- **Startup:** autotiling, cliphist watcher, swaybg (solid `#313131`), mako, waybar, wlsunset, and foot with tmux.
- **Idle:** the screens switch off, then wake on input. There is no lock screen.
- **Cursor:** hides after 5 s, and immediately while typing.
- **Borders:** 1 px, for tiling and floating windows.
- **Border colours:** focused `#e1e1db`, inactive `#555555`, urgent `#db3d3f`.
- **Floating by default:** `foot-float` and Pinentry.
- **Idle inhibit:** an open REAPER window stops the screens from switching off.
- **Reload:** autotiling and swaybg start once. Restart them by hand after a change.

# Differences

## 8. PC vs laptop

| Area | PC | Laptop |
|---|---|---|
| Distro and init | Arch or Artix, systemd or runit | Artix, runit |
| Displays | Two monitors: `HDMI-A-1` (LG 22BN550Y, 1920x1080) on the left and `DP-1` (LG E2011, 1600x900) on the right | Built-in `eDP-1` plus an external `HDMI-A-2` |
| Display keys | `$mod+Ctrl+h/l` focus the left / right monitor. `$mod+Ctrl+Shift+h/l` move the window there and follow it | `$mod+F1` internal only (with wlsunset). `$mod+F2` external only. `$mod+F3` both. `$mod+F2` and `$mod+F3` also stop wlsunset |
| Screen power | None | `$mod+F11` screens off, `$mod+Shift+F11` screens on (`wlopm`) |
| Workspaces | 1 to 9 | 1 to 6 |
| Layout keys | None, autotiling only | `$mod+b` split horizontal, `$mod+n` split vertical, `$mod+s` stacking, `$mod+t` tabbed, `$mod+e` toggle split |
| Music | `$mod+m` rmpc (focus or start), on workspace 5 and outside tmux. `$mod+Ctrl+m` fuzzmpd | None (no MPD) |
| Extra apps | `$mod+Ctrl+w` Thunderbird. `$mod+Shift+f` fsearch | `$mod+Shift+g` fuzzplay (Steam games) |
| Power menu | `fuzzpowerpc` (systemctl) | `fuzzpowerlaptop` (loginctl) |
| Idle | Screens off after 300 s. No suspend | Screens off after 200 s, suspend after 600 s |
| Idle inhibit | REAPER | REAPER, DuckStation, any window titled `mpv` |
| Extra autostart | None | pipewire, pipewire-pulse, wireplumber, batsignal, a user D-Bus session, brightness set to 8% |
| Battery | None | batsignal: warning at 25%, critical at 20%, suspend at 15%, and a notice at 90% when charging |
| System snippets | Not loaded | `include /etc/sway/config.d/*` |
| Touchpad | Configured but unused | Tap to click, natural scroll, disable while typing |
| Login | Automatic on tty1 | Console login with a username and password, then Sway starts |
