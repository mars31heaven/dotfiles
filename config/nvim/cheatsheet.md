# Neovim Cheatsheet

**Leader = `Space`.** Notation: `<C-x>` = Ctrl+x, `<CR>` = Enter.
Requirements: Neovim 0.10+, `fzf`, `fd` (or `fdfind`), optional `zoxide`, `eza`, an `open` script.

## 1. Files and navigation

| Key | Action |
|---|---|
| `<leader>f` | Fuzzy-find files in cwd (hidden and ignored included, `.git` excluded) |
| `<leader>g` | Live grep |
| `<leader>s` | Grep word under cursor |
| `<leader>o` | Recent files |
| `<leader>b` | Open buffers |
| `<leader>e` / `-` | Oil file manager (current file's directory) |
| `<leader>n` | New file: pick a folder from `~`, type a name (`sub/name.md` creates folders) |

### Picker keys (files)
| Key | Action |
|---|---|
| `<CR>` | Edit file (PDFs, images, media, archives open externally) |
| `<C-o>` | Force external open |
| `<C-g>` | Toggle `.gitignore` filtering |
| `<Tab>` | Multi-select (fzf default) |

### Shortcut jumps (per-tab working directory, `:tcd`)
| Key | Action |
|---|---|
| `<leader>j <name>` | Jump to shortcut, then fuzzy files |
| `<leader>l <name>` | Jump to shortcut, then Oil |
| `<leader>cc` | Fuzzy jump: shortcuts + zoxide history |
| `<leader>cf` | `fcd`: pick a directory under cwd |
| `<leader>cd` | `:tcd` to the current file's directory |

Shortcut names: `h` ~ · `d` Documents · `D` Downloads · `dfs` .dotfiles · `dx` dotfiles/bin · `dcf` dotfiles/config · `x` ~/.local/bin · `shr` ~/.local/share · `src` ~/.local/src · `cf` ~/.config · `ca` ~/.cache · `M` /mnt · `T` /tmp.
They fire as soon as unambiguous. For `d`, press `<CR>`. Bare `<CR>` opens the picker. `<Esc>` cancels.
In directory pickers: `<CR>` = files there, `<C-e>` = Oil there.
Directories you visit are added to zoxide, so the shell's `z` knows them.

## 2. Oil (file manager)

| Key | Action |
|---|---|
| `<CR>` | Open file or directory |
| `-` | Parent directory |
| `_` | Open cwd |
| `~` | `:tcd` here (check `g?` for your version) |
| `<C-x>` / `<C-v>` | Open in horizontal / vertical split |
| `<C-r>` | Refresh |
| `<leader>f` | Fuzzy find in the directory Oil shows |
| `gx` | Open externally |
| `g?` | Help |
| `q` | Close |

Edit the listing like text (rename, delete, new lines), then `:w` to apply.
The oil-copy plugin adds a copy keymap (verify its key in the plugin README).

## 3. Windows, tabs, buffers, tmux

| Key | Action |
|---|---|
| `<leader>v` / `<leader>-` | Vertical / horizontal split |
| `<C-h/j/k/l>` | Move between splits; at the edge, move between **tmux panes** |
| `<C-Arrows>` | Resize split |
| `<leader>t` | New tab |
| `<leader>J` / `<leader>K` | Next / previous tab |
| `<leader>d` | Close tab |
| `<leader>]` / `<leader>[` | Next / previous buffer |

Each tab has its own working directory.

## 4. Editing

| Key | Action |
|---|---|
| `<leader>w` | Save |
| `<leader>q` | Quit window |
| `ZZ` | Save if modified (does not quit) |
| `<leader>S` | Start a replace-all (`:%s//g`, cursor in the pattern) |
| `<leader>r` | Reload `init.lua` (Vimwiki globals need a restart) |
| `<leader>h` | Clear search highlight |
| `<F5>` | Insert date and time (`2026-12-14 09:30`) |
| `oo` / `OO` | Blank line below / above, cursor stays |
| `.` in visual mode | Repeat last change on each selected line |
| `<leader>en` / `<leader>pt` | Toggle spellcheck: English / Portuguese (BR) |

Delay note: `<leader>e` waits 500 ms for `n`, and `o` waits for `oo`.

Automatic behaviour:
- Cursor returns to its last position when a file reopens.
- No automatic comment continuation on new lines.
- Trailing whitespace is stripped on save, except in Markdown/Vimwiki and special buffers.
- Markdown, Vimwiki, text and gitcommit files wrap at word boundaries, spell off.
- Undo history persists across sessions (`~/.local/state/nvim/undo`). Swap files are off.
- System clipboard is shared (`unnamedplus`). Mouse is on.
- Search ignores case unless you type a capital.
- Tabs are 4 spaces.
- Relative line numbers. Global statusline shows file, modified flag, cwd, filetype and position.

## 5. Vimwiki (vault: `Documentos-Sincronizados/Wiki`)

| Key / command | Action |
|---|---|
| `<leader>W` | Open the wiki index |
| `<CR>` on a link | Follow (or create) the link |
| `<Backspace>` | Go back |
| `<Tab>` / `<S-Tab>` | Next / previous link |
| `<leader>x` | Toggle checkbox (normal and visual mode) |
| `<leader>I` or `:WikiIndex` | Rebuild `index.md` grouped by folder. **Replaces the whole file** and only runs inside `index.md` |
| `:VimwikiGenerateLinks` | Flat list of all pages |
| `:VimwikiCheckLinks` | Find broken links |

Behaviour:
- Markdown syntax, `.md`, links written with extension (Markor and Obsidian compatible).
- Only files inside the vault count as wiki files.
- Vimwiki's global `<leader>w…` mappings are disabled, so `<leader>w` saves instantly.
- **Autosave:** every regular file inside the vault save on leaving insert mode, text change, focus loss and buffer leave.
- Hidden folders (such as `.obsidian`) are skipped in the index.

## 6. `todo.txt` (inside the vault, Markor format, autosaved)

| Key | Action |
|---|---|
| `<CR>` in insert mode | New line that starts with today's date |
| `<leader>n` | New dated task below the current line (replaces "new file" in this buffer) |
| `<leader>x` | Toggle done: `x <done date> <created date> task`. Removes `(A)` priority |

## 7. Plugins

| Plugin | Role |
|---|---|
| lazy.nvim | Plugin manager. Installs itself on first run. No update checker |
| vimwiki | Notes |
| fzf-lua | Pickers. Also replaces `vim.ui.select` |
| oil.nvim | File manager. Default for `nvim some/dir` |
| oil-copy.nvim | Copy helper for Oil |

## 8. Colors

Dark theme: background `#313131`, text `#e1e1db`, accent `#de7484`, errors `#db3d3f`.
