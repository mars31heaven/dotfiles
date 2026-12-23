# dotfiles

Personal configuration for Arch and Artix Linux. It runs Sway with no display manager. On the PC, tty1 logs in automatically and `zprofile` starts Sway. On the laptop, login happens at the console with a username and password, and Sway starts from there.

| Machine | Distro | Init | CPU |
|---|---|---|---|
| Desktop PC | Arch or Artix | systemd or runit | AMD |
| Laptop | Artix | runit | Intel |

The PC also acts as a small home server: Navidrome streams the music library, a custom plugin scrobbles to Libre.fm, and Tailscale gives remote SSH and Navidrome access. These server parts are set up on the PC with systemd only.

## Install

Prerequisites: a base Arch or Artix install, a user in the `wheel` group with `sudo`, and `git`.

```sh
git clone <repository-url> ~/.dotfiles
cd ~/.dotfiles
./install        # normal user, not root
```

The installer detects the machine from the CPU vendor (Intel = laptop, AMD = PC), shows the result and asks for confirmation. It stops if the distro doesn't match the machine. It is safe to re-run. It:

- configures pacman, and on Artix enables Arch's `extra` and `multilib` repositories
- installs the lists in `packages/` (official repos, then `yay` and the AUR)
- enables services (systemd or runit), UFW rules and a sudoers drop-in
- symlinks the configs into `$HOME`, renaming real files in the way to `*.bak.<timestamp>`
- installs the Neovim plugins at the versions pinned in `lazy-lock.json`, so a reinstall reproduces the tested setup
- sets Zsh as the login shell
- clones `albumlog` and `audioedit` into `~/.local/src`, and the personal data repositories into `~/.local/share`
- on the PC, creates `~/Music` and the MPD playlist folder
- on the PC with systemd, enables `tailscaled` and `sshd`, builds the Libre.fm plugin, and enables the Navidrome service and the daily database backup timer
- on the laptop, adds the backlight udev rule and keeps `bluetoothd` down until needed

### After the installer

1. Log out and back in, so the group changes (`wheel`, `video`) apply.
2. **PC:** mount the drives, then create the symlinks inside `~/Music` that point to them. The installer can't do this.
3. **PC:** run `mpc update`. MPD has `auto_update` off, so new music is only indexed on request.
4. **PC:** run `sudo tailscale up` and log in through the link it prints.
5. **PC:** restore the Navidrome database backup (see Navidrome below), or create the user again and let it rescan.
6. **PC:** in the Navidrome web UI, open **Plugins > Libre.fm Scrobbler**, enter the three values, tick your user and enable it.
7. Add the credentials that are not in this repository (see the last section).

## Workflow

The system is built around the keyboard, plain text and small scripts that each do one job.

**Terminal.** On both machines, one foot window holds a persistent tmux session on workspace 1. `Super+Return` always returns to it. `Super+Shift+m/e/n` open or focus its lf, Neovim and wiki windows, so nothing starts twice and closing the terminal never loses state. On the PC, rmpc runs in its own window on workspace 5. Shell, tmux, lf, Neovim, zathura and mpv share Vim-style keys, and every tool uses the same palette.

**Notes and tasks.** Notes live in a Vimwiki vault synced with Syncthing and edited on the phone with Markor. The vault path differs per machine and is detected by Neovim. Neovim autosaves the vault. `todo.txt` follows the Markor format, and the `td` and `ta` shell commands open it or append to it without leaving the terminal.

**Music.**
1. `cdrip` rips discs with whipper, with MusicBrainz matching and AccurateRip verification.
2. `albumartworkfix` prepares and embeds the cover art.
3. `flac2opus`, `flac2mp3` and `nvimselectopusconvert` make lossy copies of lossless files, with verification and confirmation before the originals are deleted.
4. MPD and rmpc play the library on the PC, with `mpf` and `fuzzmpd` for quick queueing.
5. Navidrome streams the same library to the phone and the browser, and scrobbles to Libre.fm through a custom plugin.
6. Listening in mpv and MPD is scrobbled to Libre.fm and to a local log. `sfm` summarises that log, and `albumlog` keeps an album diary and wishlist.
7. `cdrburn` writes gapless audio CD-Rs.
8. `cdrbkp` backs up data CD-Rs.

**Everyday tasks.** `fuzzel` is the launcher, and the `fuzz*` scripts add menus for passwords, power, recording, games and MPD. `printscan` handles the printer and scanner. Photo, video and PDF helpers cover batch work. `movedir` moves folders between drives safely. `open` sends any file to the right program, from lf, fzf or Neovim. There are also calendar and weather popups invoked via Sway keybindings.

**Two machines, one repository.** The `.pc` and `.laptop` variants, per-machine shell files, a CPU check in the installer and `pkglist` keep both machines reproducible from the same repository.

## Layout

| Path | Contents |
|---|---|
| `bin/` | Personal scripts. On `PATH` directly from the repository (set in `zshenv`), not symlinked |
| `config/` | Application configs, linked into `~/.config` |
| `config/*/*.pc`, `*.laptop` | Machine variants. The installer links the one that matches |
| `config/navidrome/` | `navidrome.toml` only. The database and plugin folder stay local |
| `config/systemd/user/` | User units for Navidrome and its database backup |
| `src/librefmplugin/` | Source of the Libre.fm scrobbler plugin and its build script |
| `packages/` | `repo-<machine>.txt` and `aur-<machine>.txt`, generated with `bin/pkglist` |
| `share/` | Desktop entries and sounds, linked into `~/.local/share` |
| `etc/` | NetworkManager dispatcher scripts. Not installed automatically |
| `zshenv` | Environment, linked to `~/.zshenv` |

`.gitignore` excludes `*.wasm`, `*.ndp`, database files and `navidrome-backup/`, so build output and Navidrome data never reach the repository.

`~/.local/bin` holds the tools cloned into `~/.local/src` (`albumlog`, `audioedit`) and the `preview` link used by lf and fzf (which is stored inside the lf config folder).

## Environment

- **Defaults:** `nvim` as editor, `nvimpager` as pager and man pager, `qutebrowser`, `foot`, `zathura`, `swayimg`, `mpv`, and `open` as the opener.
- **XDG:** config, cache and data live under the XDG directories. Zsh, GnuPG, pass, Go and Cargo are relocated, and Python bytecode goes to `~/.cache/pycache`.
- **Machine-specific shell:** `config/shell/pc` or `config/shell/laptop` sets the prompt, power aliases and `WIKI_DIR`.
- **MPD variables (optional):** `MPD_HOST` and `MPD_PORT` (default `127.0.0.1:6600`) are read by `mpf`. `MPD_MUSIC_DIR` (default `~/Music`) tells `mpf` where the library is, so it can copy the current track's folder.
- **Palette:** one palette is shared by Sway, foot, Neovim, qutebrowser, tmux, waybar, zathura and rmpc.
  - Background `#313131`, text `#e1e1db`, accent `#de7484`, urgent `#db3d3f`.
- **Fonts:** Romande for UI and serif, Hermit for monospace.

## Stack

| Area | Tools |
|---|---|
| Compositor | Sway, Waybar, Mako, swaybg, swayidle, wlsunset |
| Launcher and menus | fuzzel, cliphist, `fuzz*` scripts |
| Terminal | foot, tmux, Zsh |
| Editor | Neovim with lazy.nvim: Vimwiki, fzf-lua, oil.nvim |
| Files | lf with a custom `preview` script, fzf, zoxide |
| Web, docs, images | qutebrowser, Waterfox, zathura, swayimg |
| Audio and video | mpv, PipeWire, mpd and rmpc (PC only) |
| Streaming server | Navidrome (user service), Tailscale, sshd (PC only) |

## Music library (PC)

- `~/Music` contains only symlinks, one per drive or collection (for example `00-hdd1-punk`, `00-ssd1-eac`). MPD and Navidrome index their contents, and each symlink name is a top-level folder.
- `mpd.conf` enables `follow_inside_symlinks` and `follow_outside_symlinks`, and disables `auto_update`. After adding or moving music, run `mpc update`.
- MPD runs as a systemd user service on Arch. On Artix (runit) it has to be started from the Sway config.
- If a drive is not mounted, its symlink is broken and MPD skips it.

## Navidrome (PC, systemd)

- **Config:** `config/navidrome/navidrome.toml` is linked to `~/.config/navidrome/navidrome.toml`. It sets `MusicFolder` and `DataFolder` (`~/.config/navidrome`).
- **Service:** `navidrome.service` is a user unit (`systemctl --user status navidrome`). The web UI listens on port 4533.
- **Data:** the database (`navidrome.db`), artwork and plugins live in `~/.config/navidrome`. Only single files are linked, so none of this enters the repository.
- **Scans:** manual only, like MPD. `navidrome.toml` turns off the startup scan, the schedule and the file watcher. After `mpc update --wait`, start a scan from the web UI (activity menu), or run `navidrome scan --configfile ~/.config/navidrome/navidrome.toml`.
- **Upgrades:** the database migrates on the first start of a new version, which can take about a minute on a large library. Back it up before upgrading. If errors such as `cannot read time.Time ... want INTEGER Unix milliseconds` appear afterwards, restart the service so the old process is replaced.

### Libre.fm scrobbler plugin

A custom plugin, written in Go and built with TinyGo, scrobbles plays from Navidrome to Libre.fm.

- **Source:** `src/librefmplugin/` (`main.go`, `manifest.json`, `go.mod`, `go.sum`, `librefmpluginbuild`).
- **Build:** `src/librefmplugin/librefmpluginbuild` clones the Navidrome source (needed by `go.mod`), builds `plugin.wasm`, zips it into `librefm.ndp` and copies it to `~/.config/navidrome/plugins`. It needs `go`, `tinygo`, `binaryen` and `zip`. Keep the cloned SDK on the tag that matches the installed Navidrome version.
- **Settings:** in the web UI, under **Plugins > Libre.fm Scrobbler**, enter `api_key`, `api_secret` and `session_key`, tick the user and enable the plugin. These values are stored in `navidrome.db`, not in the repository. Keep a copy in the password store.
- **Session key:** it comes from `auth.getMobileSession` (username and password hash, signed with the API secret) and does not expire.
- **Check:** `journalctl --user -u navidrome -f | grep -i -E "librefm|plugin"` shows `nowplaying`, `scrobble` and `status=200 ... <lfm status="ok">`.
- **Retries:** Navidrome retries failed sends. A reply of code 91 (`Already scrobbled`) counts as success.
- **Offline plays on a phone:** these are scrobbled only if the client stores them and submits them to Navidrome later. This depends on the client.

### Database backup

- `bin/navidromebackup` makes a consistent copy with `sqlite3 .backup`, checks it, compresses it with `zstd`, and keeps only the newest 2 in `~/Documents/backups/navidrome` (mode 700). Set `NAVIDROME_BACKUP_KEEP` to change the number.
- `navidromebackup.timer` runs it daily.
- The backups contain secrets (Libre.fm values and user data). Never commit them.
- **Restore:**
  ```sh
  systemctl --user stop navidrome
  zstd -d -c <backup>.db.zst > ~/.config/navidrome/navidrome.db
  rm -f ~/.config/navidrome/navidrome.db-wal ~/.config/navidrome/navidrome.db-shm
  systemctl --user start navidrome

## Remote access (PC)

Tailscale connects the PC, the laptop and the phone in one private network.

- `tailscaled` and `sshd` are enabled by the installer. After a fresh install, run `sudo tailscale up` once and log in.
- Check with `tailscale status` and `tailscale ip -4`.
- **SSH:** `ssh <user>@<machine name or tailscale IP>` from any device on the tailnet.
- **Navidrome:** `http://<machine name or tailscale IP>:4533`.

### Firewall (UFW, PC)

| Port | Allowed from |
|---|---|
| 22/tcp (SSH) | The `tailscale0` interface; the local network (rate-limited) |
| 4533/tcp (Navidrome) | The `tailscale0` interface; the local network |
| 1714:1764 tcp/udp (KDE Connect) | The local network |
| 5001/tcp, 1900/udp | The local network |

The local network is set by `LAN_CIDR` at the top of `install` (`192.168.15.0/24`). Nothing is open to the wider internet. The laptop keeps its previous rules, open on all interfaces.

## Key behaviours

- **Persistent terminal (both machines):** see Workflow. `tmuxgo` creates and focuses named windows; `tmuxnew` opens an independent session in its own window.
- **tmux:** Alt-based bindings, with the prefix on `Alt+Space`.
- **Zsh:** Vi mode, history substring search, autosuggestions, syntax highlighting, fzf and zoxide.
- **Neovim:**
  - Per-tab working directories, with shortcut jumps that mirror the shell's directory aliases.
  - Vimwiki notes in a synced vault, with autosave and Markor-compatible `todo.txt`.
  - The vault path is the first existing entry of a list in `init.lua`.
- **Scrobbling:** mpv's `music` profile (`mm` alias) loads a Libre.fm scrobbler script that queues scrobbles offline. Credentials are kept out of the repository.
- **Laptop:** battery alerts through `batsignal`, idle suspend after 600 s, display-mode keys (`F1` to `F3`), no TLP stack.
- **PC:** two-monitor layout with monitor focus and move keys, MPD with rmpc, and screens off after 300 s with no suspend.

## Scripts in `bin/`

### Audio: ripping, burning and converting

| Script | Purpose |
|---|---|
| `cdrip` | Loop that rips audio CDs with whipper, matching MusicBrainz or falling back to an `unmatched` folder; supports CD-Rs |
| `cdrburn` | Burns WAV or FLAC to an audio CD-R, gapless (disc-at-once), converting to 16-bit/44.1 kHz first |
| `cdrbkp` | Loop that copies data CD-Rs to a backup folder, named by disc label |
| `flac2opus` | Converts lossless files in the current folder to Opus, with a size estimate and confirmation |
| `flac2mp3` | Same, to VBR MP3 |
| `nvimselectopusconvert` | Folders are picked in Neovim, reviewed with size estimates, then converted to Opus recursively |
| `albumartworkfix` | Saves folder art as `cover.jpg` (max 600x600) and embeds it in every track |
| `audiorec` | Records system audio to 24-bit FLAC |
| `dig` | Offers five random albums with cover art and 30-second previews, then plays the chosen one in MPD |

### Music: playback, scrobbling and stats

| Script | Purpose |
|---|---|
| `mpf` | MPD menu with mpc and fzf, split into Play next, Queue, Play now, Playlist and Copy folder. `mpf next`, `queue`, `now`, `playlist` or `folder` opens one menu directly. "Random album from folder" and "Random tracks from folder" draw from any library folder, such as `00-hdd1-cdrs/<artist>`. Needs `mpc`, `fzf` and `wl-clipboard` |
| `fuzzmpd` | Artist and album picked with fuzzel, then played in MPD |
| `librefmscrobbler` | Manually scrobbles an album folder to Libre.fm and the mpdscribble log by reading its metadata |
| `sfm` | Top tracks and artists from the mpdscribble log, by period |
| `mistaggedmusicreport` | Lists files in the MPD library with missing or placeholder tags, sorted into five tiers (no tags first) with a per-folder count |
| `navidromebackup` | Backs up the Navidrome database and keeps the newest copies |

### Menus and desktop

| Script | Purpose |
|---|---|
| `fuzzpass`, `passmenu` | Copy or type password-store entries, using fuzzel |
| `fuzzrec` | Screen and audio recorder menu |
| `fuzzplay` | Launches Steam games from a fuzzel list |
| `fuzzpowerpc`, `fuzzpowerlaptop` | Power menu, with systemctl or loginctl |
| `itoggle` | Toggles idle management |
| `datetimeweather`, `fullweather` | Date, calendar and weather popups (both machines) |
| `open` | Opens a file in the right program by type |
| `webcam` | Shows the webcam in mpv |

### tmux workspace

| Script | Purpose |
|---|---|
| `tmuxattach` | Creates and attaches the persistent `workspace` session |
| `tmuxgo` | Focuses or creates named windows, and reopens foot if it was closed |
| `tmuxnew` | Opens an independent tmux session in its own window |
| `focusorrun` | Focuses a Sway window by app-id, or starts it |
| `footlfcd` | Opens lf in foot, keeping the final directory. Used as the file manager by other programs |

### Files, photos, video and documents

| Script | Purpose |
|---|---|
| `movedir` | Moves a folder's contents between drives with rsync. It shows a preview first, and on conflicts the source replaces the destination. It then verifies with checksums, and asks about deleting the source only after a clean check. `-n` previews only, `-k` never offers deletion. Refuses to write to a drive path that is not mounted. Needs `rsync` |
| `lowerext` | Lowercases file extensions recursively |
| `normalizefilesnames` | Repairs mojibake in file names, with a preview before renaming |
| `findphotoduplicates` | Reports exact duplicate photos, by folder |
| `compresskodak`, `cybershotimagesvariations` | Image resizing and camera-style variations |
| `compressvideos`, `reduztamvideocybershot`, `reduzmuitotamvideoxaiomi` | Video compression |
| `reduztampdf` | PDF compression with Ghostscript |

### System

| Script | Purpose |
|---|---|
| `pkglist` | Regenerates `packages/*.txt` for the current machine |
| `gitautopushsetup` | Sets up a systemd timer that auto-commits and pushes a repository |
| `getdotfilessymlinks` | Lists symlinks in `~/.config` that point into the dotfiles |
| `syncthingtoggle` | Starts or stops Syncthing |
| `printscan` | Menu for printing and scanning on the Epson L3250 |

## Cheatsheets

- Neovim: `config/nvim/cheatsheet.md`
- tmux: `config/tmux/cheatsheet.md`
- Sway (PC and laptop, shared section plus differences): `config/sway/cheatsheet.md`

## Maintenance

- **Packages:** run `bin/pkglist`, or edit `packages/*.txt`. The PC list needs `navidrome`, `ffmpeg`, `go`, `tinygo`, `binaryen`, `zip`, `sqlite`, `zstd`, `tailscale` and `openssh`.
- **New symlink:** add `"path-in-repo:path-in-home"` to a `LINKS_*` list in `install`.
- **New service:** add it to the `SYSTEMD_*` or `RUNIT_*` lists in `install`.
- **Firewall:** edit section 11 of `install`. Change the local network with `LAN_CIDR`.
- **Navidrome upgrade:** run `navidromebackup` first, then upgrade, then rebuild the plugin with `librefmpluginbuild`.
- **Plugin updates:** `:Lazy update`, then test, then commit `lazy-lock.json`. `:Lazy restore` returns to the committed versions.
- **Wiki path:** edit the candidate list in `init.lua` and `WIKI_DIR` in `config/shell/<machine>`.
- **Shell functions:** `aliasrc` and `functionrc` load in interactive shells only, because each starts with a guard that returns early otherwise. `footlfcd` does not source `.zshrc`. It runs `lf` directly and then starts a new shell in lf's final directory, so it doesn't depend on these files. If a script needs one of these functions, put it in a file in `bin/` instead of `functionrc`.
- **Syntax check:** `bash -n bin/<script>` for bash scripts, `zsh -n` for zsh ones.

## Security notes

- The sudoers drop-in allows passwordless `pacman`, `reboot` and `poweroff`. Passwordless `pacman` can install arbitrary packages, so treat it as passwordless root on a machine you control.
- `movedir` deletes from the source only after a checksum check and a typed `yes`. It never deletes from the destination.
- On the PC, SSH and Navidrome are reachable only from the local network and the tailnet. Keep `navidrome.toml` free of secrets, and never commit database backups.

## Not in this repository

The mpdscribble and librefmscrobbler credentials, the password store and GnuPG data, the `albumlog.m` and `mpdscribble.m` data repositories, the Navidrome database and its backups, the Libre.fm API key, secret and session key, and the Tailscale login.
