# dotfiles

Personal configuration for Arch and Artix Linux. It runs Sway with no display manager. On the PC, tty1 logs in automatically and `zprofile` starts Sway. On the laptop, login happens at the console with a username and password, and Sway starts from there.

| Machine | Distro | Init | CPU |
|---|---|---|---|
| Desktop PC | Arch or Artix | systemd or runit | AMD |
| Laptop | Artix | runit | Intel |

## Install

Prerequisites: a base Arch or Artix install, a user in the `wheel` group with `sudo`, and `git`.

```sh
git clone <repository-url> ~/.dotfiles
cd ~/.dotfiles
./install        # normal user, not root
```

The installer asks for the machine type (laptop or PC) and stops if the CPU vendor or distro doesn't match. It is safe to re-run. It:

- configures pacman, and on Artix enables Arch's `extra` and `multilib` repositories
- installs the lists in `packages/` (official repos, then `yay` and the AUR)
- enables services (systemd or runit), UFW rules and a sudoers drop-in
- symlinks the configs into `$HOME`, renaming real files in the way to `*.bak.<timestamp>`
- installs the Neovim plugins at the versions pinned in `lazy-lock.json`, so a reinstall reproduces the tested setup
- sets Zsh as the login shell
- clones `albumlog` and `audioedit` into `~/.local/src`, and the personal data repositories into `~/.local/share`
- on the laptop, adds the backlight udev rule and keeps `bluetoothd` down until needed

## Workflow

The system is built around the keyboard, plain text and small scripts that each do one job.

**Terminal.** On both machines, one foot window holds a persistent tmux session on workspace 1. `Super+Return` always returns to it. `Super+Shift+m/e/n` open or focus its lf, Neovim and wiki windows, so nothing starts twice and closing the terminal never loses state. On the PC, rmpc runs in its own window on workspace 5. Shell, tmux, lf, Neovim, zathura and mpv share Vim-style keys, and every tool uses the same palette.

**Notes and tasks.** Notes live in a Vimwiki vault synced with Syncthing and edited on the phone with Markor. The vault path differs per machine and is detected by Neovim. Neovim autosaves the vault. `todo.txt` follows the Markor format, and the `td` and `ta` shell commands open it or append to it without leaving the terminal.

**Music.**
1. `cdrip` rips discs with whipper, with MusicBrainz matching and AccurateRip verification.
2. `albumartworkfix` prepares and embeds the cover art.
3. `flac2opus`, `flac2mp3` and `nvimselectopusconvert` make lossy copies of lossless files, with verification and confirmation before the originals are deleted.
4. MPD and rmpc play the library on the PC, with `mpf` and `fuzzmpd` for quick queueing.
5. Listening is scrobbled to Libre.fm and to a local log. `sfm` summarises that log, and `albumlog` keeps an album diary and wishlist.
6. `cdrburn` writes gapless audio CD-Rs, and `cdrbkp` backs up data CD-Rs.

**Everyday tasks.** `fuzzel` is the launcher, and the `fuzz*` scripts add menus for passwords, power, recording, games and MPD. `printscan` handles the printer and scanner. Photo, video and PDF helpers cover batch work. `open` sends any file to the right program, from lf, fzf or Neovim. Weather popups open on both machines.

**Two machines, one repository.** The `.pc` and `.laptop` variants, per-machine shell files, a CPU check in the installer and `pkglist` keep both machines reproducible from the same repository.

## Layout

| Path | Contents |
|---|---|
| `bin/` | Personal scripts. On `PATH` directly from the repository (set in `zshenv`), not symlinked |
| `config/` | Application configs, linked into `~/.config` |
| `config/*/*.pc`, `*.laptop` | Machine variants. The installer links the one that matches |
| `packages/` | `repo-<machine>.txt` and `aur-<machine>.txt`, generated with `bin/pkglist` |
| `share/` | Desktop entries and sounds, linked into `~/.local/share` |
| `etc/` | NetworkManager dispatcher scripts. Not linked automatically |
| `zshenv` | Environment, linked to `~/.zshenv` |

`~/.local/bin` holds the tools cloned into `~/.local/src` (`albumlog`, `audioedit`) and the `preview` link used by lf and fzf.

## Environment

- **Defaults:** `nvim` as editor, `nvimpager` as pager and man pager, `qutebrowser`, `foot`, `zathura`, `swayimg`, `mpv`, and `open` as the opener.
- **XDG:** config, cache and data live under the XDG directories. Zsh, GnuPG, pass, Go and Cargo are relocated, and Python bytecode goes to `~/.cache/pycache`.
- **Machine-specific shell:** `config/shell/pc` or `config/shell/laptop` sets the prompt, power aliases and `WIKI_DIR`.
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

## Key behaviours

- **Persistent terminal (both machines):** see Workflow. `tmuxgo` creates and focuses named windows; `tmuxnew` opens an independent session in its own window.
- **tmux:** Alt-based bindings, with the prefix on `Alt+Space`.
- **Zsh:** Vi mode, history substring search, autosuggestions, syntax highlighting, fzf and zoxide.
- **Neovim:**
  - Per-tab working directories, with shortcut jumps that mirror the shell's directory aliases.
  - Vimwiki notes in a synced vault, with autosave and Markor-compatible `todo.txt`.
  - The vault path is the first existing entry of a list in `init.lua`.
- **Scrobbling:** mpv's `music` profile (`mm` alias) loads a Libre.fm scrobbler script that queues scrobbles offline. Credentials are kept out of the repository.
- **Laptop:** battery alerts through `batsignal`, idle suspend after 600 s, display-mode keys (`F1` to `F3`), and no TLP stack.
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
| `mpf` | MPD menu with mpc and fzf: queue, play next, playlists, random picks |
| `fuzzmpd` | Artist and album picked with fuzzel, then played in MPD |
| `librefmscrobbler` | Scrobbles an album folder to Libre.fm and the mpdscribble log (`librefm`) |
| `sfm` | Top tracks and artists from the scrobble log, by period |
| `umpv` | mpv's single-instance launcher |
| `fzfpreview` | fzf preview wrapper that also plays audio |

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
| `share` | Uploads a chosen file to the public host 0x0.st and copies the link |
| `sm` | Opens another terminal |
| `webcam` | Shows the webcam in mpv |

### tmux workspace

| Script | Purpose |
|---|---|
| `tmuxattach` | Creates and attaches the persistent `workspace` session |
| `tmuxgo` | Focuses or creates named windows, and reopens foot if it was closed |
| `tmuxnew` | Opens an independent tmux session in its own window |
| `focusorrun` | Focuses a Sway window by app-id, or starts it |
| `footlfcd` | Opens lf in foot, keeping the final directory |

### Files, photos, video and documents

| Script | Purpose |
|---|---|
| `lowerext` | Lowercases file extensions recursively |
| `normalizefilesnames` | Repairs mojibake in file names, with a preview before renaming |
| `findphotoduplicates` | Reports exact duplicate photos, by folder |
| `compresskodak`, `cybershotimagesvariations` | Image resizing and camera-style variations |
| `marcarimagensvendas` | Adds a seller watermark to photos |
| `compressvideos`, `reduztamvideocybershot`, `reduzmuitotamvideoxaiomi` | Video compression |
| `reduztampdf` | PDF compression with Ghostscript |
| `gerarcardsverticais` | Makes vertical 9:16 text cards, written in Neovim |
| `md2docx` | Converts Markdown to DOCX with Pandoc and an optional template |
| `clearia` | Deletes torrent, xml, sqlite and thumb files recursively; destructive, matches by loose name |

### System

| Script | Purpose |
|---|---|
| `pkglist` | Regenerates `packages/*.txt` for the current machine |
| `gitautopushsetup` | Sets up a systemd timer that auto-commits and pushes a repository |
| `getdotfilessymlinks` | Lists symlinks in `~/.config` that point into the dotfiles |
| `syncthingtoggle` | Starts or stops Syncthing |
| `printscan` | Menu for printing and scanning on the Epson L3250 |
| `printersetup` | NetworkManager dispatcher logic that updates the printer's IP |
| `mks` | Creates an executable file |
| `abc` | Prints the alphabet |

## Cheatsheets

- Neovim: `config/nvim/cheatsheet.md`
- tmux: `config/tmux/cheatsheet.md`
- Sway (PC and laptop, shared section plus differences): `config/sway/cheatsheet.md`

## Maintenance

- **Packages:** run `bin/pkglist`, or edit `packages/*.txt`.
- **New symlink:** add `"path-in-repo:path-in-home"` to a `LINKS_*` list in `install`.
- **New service:** add it to the `SYSTEMD_*` or `RUNIT_*` lists in `install`.
- **Plugin updates:** `:Lazy update`, then test, then commit `lazy-lock.json`. `:Lazy restore` returns to the committed versions.
- **Wiki path:** edit the candidate list in `init.lua` and `WIKI_DIR` in `config/shell/<machine>`.

## Not in this repository

The mpdscribble and librefmscrobbler credentials, the password store and GnuPG data, and the `albumlog.m` and `mpdscribble.m` data repositories.
