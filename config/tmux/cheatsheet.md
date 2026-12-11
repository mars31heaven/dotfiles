# tmux Cheatsheet

**Notation:** `M-` = Alt. **Prefix** = `M-Space` (Alt+Space).
Keys marked "no prefix" work directly. Super (`$mod`) is handled by Sway, not tmux.

## Base behaviour

| Setting | Value |
|---|---|
| Terminal type | `tmux-256color`, RGB enabled for `foot*` |
| Default shell | `/usr/bin/zsh` |
| Escape delay | 10 ms |
| Focus events | on |
| Window / pane numbering | starts at 1 |
| Renumber windows | on (no gaps after closing) |
| Scrollback | 50,000 lines |
| Copy-mode keys | vi |
| Terminal title setting | off |
| Passthrough | on (for image protocols) |
| Automatic rename | off (names are fixed; `tmuxgo` finds windows by name) |

## Prefix

| Key | Action |
|---|---|
| `M-Space` | Prefix (replaces `C-b`) |
| `M-Space` `M-Space` | Send the prefix to the program inside |

## Panes (no prefix)

| Key | Action |
|---|---|
| `M-v` | Split side by side (in current directory) |
| `M-b` | Split top / bottom (in current directory) |
| `M-h` / `M-j` / `M-k` / `M-l` | Focus pane left / down / up / right |
| `M-H` / `M-J` / `M-K` / `M-L` | Resize pane left / down / up / right by 5 cells |
| `M-f` | Zoom / unzoom pane |
| `M-Q` | Kill pane |

## Windows (no prefix)

| Key | Action |
|---|---|
| `M-Enter` | New window (in current directory) |
| `M-1` … `M-9` | Go to window 1–9 |
| `M-i` | Previous window |
| `M-o` | Next window |

## Scrollback and copy mode

| Key | Action |
|---|---|
| `M-c` | Enter copy mode (scrollback) |
| `v` | Start selection (in copy mode) |
| `y` | Copy to Wayland clipboard (`wl-copy`) and exit |

Other vi keys also work in copy mode, such as `h j k l`, `/` search, `n`/`N`, `g`/`G`, `Ctrl-u`/`Ctrl-d`, and `q` to quit.

## Status bar

| Item | Setting |
|---|---|
| Position | Bottom |
| Left | Empty |
| Right | Current track from `mpc current`, refreshed every 2 s |
| Window tabs | `index  name`; the active tab has a pink index block |
| Bell | White on red, bold |
| Pane borders | Grey, active pane pink |

## Workspace windows (`tmuxattach` and `tmuxgo`)

| Window | Contents | Created |
|---|---|---|
| `shell` | `rain`, then zsh | At startup |
| `lf` | `lfcd`, then zsh | At startup |
| `nvim` | Neovim | On demand |
| `wiki` | `nvim +VimwikiIndex` | On demand |
| `htop` | htop | On demand |
| `wiremix` | wiremix | On demand |

## Sway keybindings for the workspace

| Key | Action |
|---|---|
| `Super+Return` | Focus the tmux terminal (keeps the active window) |
| `Super+Shift+m` | lf window |
| `Super+Shift+e` | Neovim window |
| `Super+Shift+n` | Vimwiki window |
| `Super+Home` | htop window |
| `Super+Shift+v` | wiremix window |
| `Super+Shift+t` | New zsh window in the workspace session |
| `Super+Ctrl+t` | Independent tmux session (`work1`, `work2`, …) in its own Foot window |
| `Super+m` | Focus or start `rmpc` (outside tmux) |

## Useful commands

| Command | Purpose |
|---|---|
| `tmuxgo focus\|shell\|lf\|nvim\|wiki\|htop\|wiremix\|new` | Manage workspace windows |
| `tmuxnew [name]` | Create a separate session |
| `tmux kill-session -t workspace` | Reset the workspace |
| `tmux ls` | List sessions |

## Features

- If Foot is closed, `tmuxgo` reopens it and reattaches to the running session.
- Windows keep fixed names, so `tmuxgo` can find them.
- New panes and windows open in the current directory.
- Alt keys work without a prefix; the prefix itself is `Alt+Space`.
