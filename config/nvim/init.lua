-- ~/.config/nvim/init.lua

-----------------------------------------------------------
-- General
-----------------------------------------------------------

vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.opt.shortmess:append("I")

local aug = vim.api.nvim_create_augroup("user", { clear = true })

vim.opt.number = true
vim.opt.relativenumber = true

vim.opt.background = "dark"
vim.opt.termguicolors = true

vim.opt.history = 1000
vim.opt.scrolloff = 10
vim.opt.sidescrolloff = 5

vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.hlsearch = true
vim.opt.incsearch = true

vim.opt.mouse = "a"
vim.opt.clipboard = "unnamedplus"

vim.opt.expandtab = true
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.autoindent = true

vim.opt.splitright = true
vim.opt.splitbelow = true

vim.opt.backspace = { "indent", "eol", "start" }
vim.opt.confirm = true

vim.opt.wildmode = { "longest", "list" }

vim.opt.laststatus = 3

vim.opt.cursorline = true
vim.opt.signcolumn = "yes"

vim.opt.showmode = false
vim.opt.showcmd = false

vim.opt.updatetime = 250
vim.opt.timeoutlen = 500

local undodir = vim.fn.stdpath("state") .. "/undo"
vim.fn.mkdir(undodir, "p")
vim.opt.undofile = true
vim.opt.undodir = undodir

vim.opt.swapfile = false

-----------------------------------------------------------
-- Appearance
-----------------------------------------------------------

local bg = "#313131"
local fg = "#e1e1db"
local muted = "#d8cfd8"
local accent = "#de7484"
local urgent = "#db3d3f"

vim.cmd("highlight clear")
vim.cmd("set t_Co=256")

vim.api.nvim_set_hl(0, "Normal", { fg = fg, bg = bg })
vim.api.nvim_set_hl(0, "NormalFloat", { fg = fg, bg = bg })
vim.api.nvim_set_hl(0, "CursorLine", { bg = "#383838" })
vim.api.nvim_set_hl(0, "CursorLineNr", { fg = accent, bold = true })
vim.api.nvim_set_hl(0, "LineNr", { fg = muted })
vim.api.nvim_set_hl(0, "Visual", { bg = "#4a4a4a" })
vim.api.nvim_set_hl(0, "Search", { fg = bg, bg = accent })
vim.api.nvim_set_hl(0, "IncSearch", { fg = bg, bg = accent })
vim.api.nvim_set_hl(0, "StatusLine", { fg = fg, bg = "#383838" })
vim.api.nvim_set_hl(0, "StatusLineNC", { fg = muted, bg = "#383838" })
vim.api.nvim_set_hl(0, "WinSeparator", { fg = "#555555", bg = bg })
vim.api.nvim_set_hl(0, "Directory", { fg = accent })
vim.api.nvim_set_hl(0, "ErrorMsg", { fg = urgent, bold = true })
vim.api.nvim_set_hl(0, "WarningMsg", { fg = accent })

-----------------------------------------------------------
-- Minimal statusline
-----------------------------------------------------------

vim.opt.statusline = table.concat({
    " ",
    "%f",
    " %m",
    "%=",
    "%{fnamemodify(getcwd(), ':~')}",
    "  ",
    "%y",
    "  ",
    "%l:%c",
    " ",
})

-----------------------------------------------------------
-- Leader mappings
-----------------------------------------------------------

local map = vim.keymap.set

-- Save / quit
map("n", "<leader>w", "<cmd>write<CR>", { desc = "Save" })
map("n", "<leader>q", "<cmd>quit<CR>", { desc = "Quit" })

-- Keep familiar Vim muscle memory, but do not quit Neovim.
map("n", "ZZ", "<cmd>update<CR>", { desc = "Save if modified" })

-- Replace all
map("n", "<leader>S", ":%s//g<Left><Left>", { desc = "Replace all" })

-- Reload configuration
map("n", "<leader>r", "<cmd>source $MYVIMRC<CR>", { desc = "Reload config" })

-----------------------------------------------------------
-- Buffers
-----------------------------------------------------------

map("n", "<leader>]", "<cmd>bnext<CR>", { desc = "Next buffer" })
map("n", "<leader>[", "<cmd>bprevious<CR>", { desc = "Previous buffer" })

-----------------------------------------------------------
-- Splits & Tmux Tiling Bridge
-----------------------------------------------------------

map("n", "<leader>v", "<cmd>vsplit<CR>", { desc = "Vertical split" })
map("n", "<leader>-", "<cmd>split<CR>", { desc = "Horizontal split" })

local function smart_navigate(direction)
    local initial_win = vim.api.nvim_get_current_win()
    vim.cmd("wincmd " .. direction)

    -- If focus did not change inside Neovim, tell tmux to jump panes instead
    if initial_win == vim.api.nvim_get_current_win() and vim.env.TMUX then
        local tmux_directions = { h = "L", j = "D", k = "U", l = "R" }
        vim.fn.system("tmux select-pane -" .. tmux_directions[direction])
    end
end

map("n", "<C-h>", function() smart_navigate("h") end, { desc = "Move Left / Outer Tmux Pane" })
map("n", "<C-j>", function() smart_navigate("j") end, { desc = "Move Down / Outer Tmux Pane" })
map("n", "<C-k>", function() smart_navigate("k") end, { desc = "Move Up / Outer Tmux Pane" })
map("n", "<C-l>", function() smart_navigate("l") end, { desc = "Move Right / Outer Tmux Pane" })

map("n", "<C-Left>", "<cmd>vertical resize -2<CR>")
map("n", "<C-Right>", "<cmd>vertical resize +2<CR>")
map("n", "<C-Up>", "<cmd>resize +2<CR>")
map("n", "<C-Down>", "<cmd>resize -2<CR>")

-----------------------------------------------------------
-- Tabs
-----------------------------------------------------------

map("n", "<leader>t", "<cmd>tabnew<CR>", { desc = "New tab" })
map("n", "<leader>J", "<cmd>tabnext<CR>", { desc = "Next tab" })
map("n", "<leader>K", "<cmd>tabprevious<CR>", { desc = "Previous tab" })
map("n", "<leader>d", "<cmd>tabclose<CR>", { desc = "Close tab" })

-----------------------------------------------------------
-- Search
-----------------------------------------------------------

map("n", "<leader>h", "<cmd>nohlsearch<CR>", { desc = "Clear search" })

-----------------------------------------------------------
-- Spell checking
-----------------------------------------------------------

map("n", "<leader>en", function()
    vim.opt_local.spell = not vim.opt_local.spell:get()
    vim.opt_local.spelllang = "en_us"
end, { desc = "English spellcheck" })

map("n", "<leader>pt", function()
    vim.opt_local.spell = not vim.opt_local.spell:get()
    vim.opt_local.spelllang = "pt_br"
end, { desc = "Portuguese spellcheck" })

-----------------------------------------------------------
-- Date/time
-----------------------------------------------------------

local function insert_datetime()
    vim.api.nvim_put({ os.date("%Y-%m-%d %H:%M") }, "c", true, true)
end

map("n", "<F5>", insert_datetime, { desc = "Insert date/time" })
-- In insert mode, insert exactly at the cursor
map("i", "<F5>", "<C-r>=strftime('%Y-%m-%d %H:%M')<CR>", { desc = "Insert date/time" })

-----------------------------------------------------------
-- Better blank lines
-----------------------------------------------------------

map("n", "oo", "m`o<Esc>``", { desc = "Blank line below" })
map("n", "OO", "m`O<Esc>``", { desc = "Blank line above" })

-----------------------------------------------------------
-- File behavior
-----------------------------------------------------------

vim.api.nvim_create_autocmd("BufReadPost", {
    group = aug,
    callback = function()
        local mark = vim.api.nvim_buf_get_mark(0, '"')
        local line_count = vim.api.nvim_buf_line_count(0)

        if mark[1] > 1 and mark[1] <= line_count then
            vim.cmd('normal! g`"zz')
        end
    end,
})

-- Remove automatic comment continuation.
vim.api.nvim_create_autocmd("FileType", {
    group = aug,
    callback = function()
        vim.opt_local.formatoptions:remove({ "c", "r", "o" })
    end,
})

-- Remove trailing whitespace on save.
-- Skipped for special buffers (Oil, etc.) and for Markdown/Vimwiki,
-- where two trailing spaces are a hard line break.
vim.api.nvim_create_autocmd("BufWritePre", {
    group = aug,
    callback = function()
        if vim.bo.buftype ~= "" then return end
        local ft = vim.bo.filetype
        if ft == "markdown" or ft == "vimwiki" then return end

        local view = vim.fn.winsaveview()
        vim.cmd([[%s/\s\+$//e]])
        vim.fn.winrestview(view)
    end,
})

-----------------------------------------------------------
-- Markdown
-----------------------------------------------------------

vim.api.nvim_create_autocmd("FileType", {
    group = aug,
    pattern = { "markdown", "vimwiki", "text", "gitcommit" },
    callback = function()
        vim.opt_local.wrap = true
        vim.opt_local.linebreak = true
        vim.opt_local.spell = false
    end,
})

-----------------------------------------------------------
-- Interface
-----------------------------------------------------------

vim.opt.ruler = true
vim.opt.title = true
vim.opt.titlestring = "nvim - %t"

-----------------------------------------------------------
-- Miscellaneous
-----------------------------------------------------------

vim.cmd("filetype plugin indent on")
vim.cmd("syntax enable")

vim.cmd("vnoremap . :normal .<CR>")

-----------------------------------------------------------
-- Vimwiki
-- (must stay above require("plugins") so the globals are set
--  before the plugin loads)
-----------------------------------------------------------

-- The vault path differs per machine. The first existing path wins,
-- so one init.lua works on both. Keep WIKI_DIR in config/shell/<machine>
-- in sync with this list.
local wiki_candidates = {
    "/media/ssd1/Users/mrcl/Documents/Documentos-Sincronizados/Wiki",  -- PC
    "/home/mrcl/Documents/Documentos-Sincronizados/Wiki",              -- laptop
}

local wiki = wiki_candidates[1]
for _, path in ipairs(wiki_candidates) do
    if vim.uv.fs_stat(path) then
        wiki = path
        break
    end
end

-- Only treat files inside the wiki path as wiki files
vim.g.vimwiki_global_ext = 0

-- Disable only Vimwiki's global <leader>w* mappings, so <leader>w (save)
-- does not wait for a second key. Links, lists and <Tab> still work.
vim.g.vimwiki_key_mappings = { global = 0 }

vim.g.vimwiki_list = {
    {
        path = wiki .. "/",
        syntax = "markdown",
        ext = ".md",
        index = "index",
        markdown_link_ext = 1,   -- links include .md (Markor/Obsidian compatible)
        auto_tags = 0,
    },
}

map("n", "<leader>W", "<cmd>VimwikiIndex<CR>", { desc = "Open wiki index" })

-- Mappings for Vimwiki and Markdown buffers
vim.api.nvim_create_autocmd("FileType", {
    group = aug,
    pattern = { "vimwiki", "markdown" },
    callback = function()
        -- remap = true is required for <Plug> mappings
        local opts = { buffer = true, silent = true, remap = true }

        vim.keymap.set("n", "<leader>x", "<Plug>VimwikiToggleListItem", opts)
        vim.keymap.set("v", "<leader>x", "<Plug>VimwikiToggleListItem", opts)
    end,
})

-- Build index.md grouped by folder. Only runs inside index.md.
-- WARNING: this replaces the whole buffer.
local function build_index()
    if vim.api.nvim_buf_get_name(0) ~= wiki .. "/index.md" then
        vim.notify("WikiIndex: open index.md first", vim.log.levels.WARN)
        return
    end

    local files = vim.fn.globpath(wiki, "**/*.md", false, true)
    local groups, dirs = {}, {}

    for _, f in ipairs(files) do
        local rel = f:sub(#wiki + 2)
        local hidden = rel:match("^%.") or rel:match("/%.")
        if rel ~= "index.md" and not hidden then
            local dir = vim.fn.fnamemodify(rel, ":h")
            if not groups[dir] then
                groups[dir] = {}
                table.insert(dirs, dir)
            end
            table.insert(groups[dir], rel)
        end
    end

    -- Root first, then folders alphabetically
    table.sort(dirs, function(a, b)
        if a == "." then return b ~= "." end
        if b == "." then return false end
        return a:lower() < b:lower()
    end)

    local lines = { "# Index" }
    for _, dir in ipairs(dirs) do
        table.sort(groups[dir], function(a, b) return a:lower() < b:lower() end)
        table.insert(lines, "")
        table.insert(lines, "## " .. (dir == "." and "Root" or dir))
        table.insert(lines, "")
        for _, rel in ipairs(groups[dir]) do
            local name = vim.fn.fnamemodify(rel, ":t:r")
            local link = rel:gsub(" ", "%%20"):gsub("%(", "%%28"):gsub("%)", "%%29")
            table.insert(lines, "- [" .. name .. "](" .. link .. ")")
        end
    end

    vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
end

vim.api.nvim_create_user_command("WikiIndex", build_index, {})
-- Not <leader>wi: that is Vimwiki's diary-index mapping.
map("n", "<leader>I", "<cmd>WikiIndex<CR>", { desc = "Rebuild wiki index" })

-----------------------------------------------------------
-- Autosave: every regular file inside the vault
-----------------------------------------------------------

local function in_wiki(buf)
    local name = vim.api.nvim_buf_get_name(buf)
    if not vim.startswith(name, wiki .. "/") then return false end

    -- Skip hidden folders such as .obsidian, .git, .stfolder
    local rel = name:sub(#wiki + 2)
    if rel:match("^%.") or rel:match("/%.") then return false end

    return true
end

vim.api.nvim_create_autocmd(
    { "InsertLeave", "TextChanged", "FocusLost", "BufLeave" },
    {
        group = aug,
        callback = function(args)
            local b = vim.bo[args.buf]
            if b.buftype == ""
                and b.modified
                and b.modifiable
                and not b.readonly
                and in_wiki(args.buf) then
                vim.api.nvim_buf_call(args.buf, function()
                    vim.cmd("silent! update")
                end)
            end
        end,
    }
)

-----------------------------------------------------------
-- todo.txt (Markor-compatible), only inside the vault
-----------------------------------------------------------

local function today() return os.date("%Y-%m-%d") end

vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
    group = aug,
    pattern = "todo.txt",
    callback = function(args)
        if not vim.startswith(vim.api.nvim_buf_get_name(args.buf), wiki .. "/") then
            return
        end
        local o = { buffer = args.buf, silent = true }

        -- Enter in insert mode starts a new line with today's date
        vim.keymap.set("i", "<CR>", function()
            if vim.api.nvim_get_current_line():match("^%s*$") then
                return "<CR>"
            end
            return "<CR>" .. today() .. " "
        end, vim.tbl_extend("force", o, { expr = true }))

        -- <leader>n: new dated task below the current line
        -- (overrides the global "new file" mapping in this buffer only)
        vim.keymap.set("n", "<leader>n", function()
            local row = vim.api.nvim_win_get_cursor(0)[1]
            vim.api.nvim_buf_set_lines(0, row, row, false, { today() .. " " })
            vim.api.nvim_win_set_cursor(0, { row + 1, 0 })
            vim.cmd("startinsert!")
        end, o)

        -- <leader>x: toggle done -> "x <done date> <created date> task"
        vim.keymap.set("n", "<leader>x", function()
            local line = vim.api.nvim_get_current_line()
            if line:match("^x ") then
                line = line:gsub("^x %d%d%d%d%-%d%d%-%d%d ", "", 1)
                line = line:gsub("^x ", "", 1)
            else
                line = line:gsub("^%([A-Z]%) ", "", 1) -- drop priority
                line = "x " .. today() .. " " .. line
            end
            vim.api.nvim_set_current_line(line)
        end, o)
    end,
})

map("n", "<leader>T", function()
    vim.cmd("edit " .. vim.fn.fnameescape(wiki .. "/todo.txt"))
end, { desc = "Open todo.txt" })

-----------------------------------------------------------
-- Plugins & navigation (lua/plugins.lua, lua/nav.lua)
-----------------------------------------------------------

require("plugins")
require("nav")
