local M = {}

M.config = {
  projects = {},
  auto_open = false,
}

-- Create dedicated namespace for highlights
local ns_id = vim.api.nvim_create_namespace("launchpad_highlights")

-- Current state
local state = {
  selected_index = 1,
  bufnr = nil,
  winnr = nil,
  top_padding = 0,
}

local function create_buffer()
  local bufnr = vim.api.nvim_create_buf(false, true)
  vim.bo[bufnr].buftype = "nofile"
  vim.bo[bufnr].bufhidden = "wipe"
  vim.bo[bufnr].swapfile = false
  vim.bo[bufnr].buflisted = false

  local winnr = vim.api.nvim_get_current_win()

  -- Save original window options (captured per-window, not global state)
  local saved_win_opts = {
    number = vim.wo[winnr].number,
    relativenumber = vim.wo[winnr].relativenumber,
    signcolumn = vim.wo[winnr].signcolumn,
    cursorline = vim.wo[winnr].cursorline,
    wrap = vim.wo[winnr].wrap,
    linebreak = vim.wo[winnr].linebreak,
  }

  -- Set launchpad-specific window options
  vim.wo[winnr].number = false
  vim.wo[winnr].relativenumber = false
  vim.wo[winnr].signcolumn = "no"
  vim.wo[winnr].cursorline = true
  vim.wo[winnr].wrap = false
  vim.wo[winnr].linebreak = false

  return bufnr, winnr, saved_win_opts
end

local function render(bufnr, winnr)
  local projects = M.config.projects

  local lines = {}
  -- ASCII art title
  table.insert(lines, " _                           _                     _ ")
  table.insert(lines, "| |    __ _ _   _ _ __   ___| |__  _ __   __ _  __| |")
  table.insert(lines, "| |   / _` | | | | '_ \\ / __| '_ \\| '_ \\ / _` |/ _` |")
  table.insert(lines, "| |__| (_| | |_| | | | | (__| | | | |_) | (_| | (_| |")
  table.insert(lines, "|_____\\__,_|\\__,_|_| |_|\\___|_| |_| .__/ \\__,_|\\__,_|")
  table.insert(lines, "                                  |_|")
  table.insert(lines, "")

  for i, project in ipairs(projects) do
    if i > 9 then break end
    local entry = string.format("[%d] %-14s %s", i, project.name, project.path)
    table.insert(lines, entry)
  end

  table.insert(lines, "")
  table.insert(lines, "[q] Quit")

  -- Find the longest line for horizontal centering
  local max_width = 0
  for _, line in ipairs(lines) do
    max_width = math.max(max_width, vim.fn.strdisplaywidth(line))
  end

  -- Get window dimensions
  local win_height = vim.api.nvim_win_get_height(winnr)
  local win_width = vim.api.nvim_win_get_width(winnr)

  -- Center content vertically
  local content_height = #lines
  local top_padding = math.max(0, math.floor((win_height - content_height) / 2))

  -- Center content horizontally
  local left_padding = math.max(0, math.floor((win_width - max_width) / 2))
  local padding_str = string.rep(" ", left_padding)

  local padded = {}
  for _ = 1, top_padding do
    table.insert(padded, "")
  end
  for _, line in ipairs(lines) do
    table.insert(padded, padding_str .. line)
  end

  vim.bo[bufnr].modifiable = true
  vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, padded)
  vim.bo[bufnr].modifiable = false

  -- Store top_padding for cursor positioning
  state.top_padding = top_padding

  -- Clear existing highlights from our dedicated namespace
  vim.api.nvim_buf_clear_namespace(bufnr, ns_id, 0, -1)

  -- Highlight the ASCII art title (6 lines)
  for i = 0, 5 do
    vim.api.nvim_buf_add_highlight(bufnr, ns_id, "Title", top_padding + i, 0, -1)
  end

  -- Highlight the selected project
  if #projects > 0 and state.selected_index >= 1 and state.selected_index <= #projects then
    local selected_line = top_padding + 7 + (state.selected_index - 1) -- 6 title lines + 1 empty line
    vim.api.nvim_buf_add_highlight(bufnr, ns_id, "CursorLine", selected_line, 0, -1)

    -- Move cursor to selected line
    vim.api.nvim_win_set_cursor(winnr, { selected_line + 1, 0 })
  end
end

local function restore_window_options(winnr, saved_opts)
  if winnr and vim.api.nvim_win_is_valid(winnr) and saved_opts then
    vim.wo[winnr].number = saved_opts.number
    vim.wo[winnr].relativenumber = saved_opts.relativenumber
    vim.wo[winnr].signcolumn = saved_opts.signcolumn
    vim.wo[winnr].cursorline = saved_opts.cursorline
    vim.wo[winnr].wrap = saved_opts.wrap
    vim.wo[winnr].linebreak = saved_opts.linebreak
  end
end

local function open_project(project, winnr, saved_opts)
  local path = vim.fn.expand(project.path)
  if vim.fn.isdirectory(path) == 0 then
    vim.notify(
      "launchpad: invalid directory: " .. project.path,
      vim.log.levels.ERROR
    )
    return
  end

  vim.fn.chdir(path)
  vim.cmd("bwipeout")
  vim.cmd("edit .")

  -- Restore window options after all commands complete
  -- Schedule to ensure any autocmds from 'edit .' have finished
  vim.schedule(function()
    restore_window_options(winnr, saved_opts)
  end)
end

local function setup_keymaps(bufnr, winnr, saved_opts)
  local opts = { buffer = bufnr, silent = true, nowait = true }
  local projects = M.config.projects

  -- Number keys for direct selection
  for i, project in ipairs(projects) do
    if i > 9 then break end
    vim.keymap.set("n", tostring(i), function()
      open_project(project, winnr, saved_opts)
    end, opts)
  end

  -- Navigation keys
  local function move_selection(delta)
    local new_index = state.selected_index + delta
    if new_index >= 1 and new_index <= math.min(#projects, 9) then
      state.selected_index = new_index
      render(bufnr, winnr)
    end
  end

  vim.keymap.set("n", "j", function() move_selection(1) end, opts)
  vim.keymap.set("n", "k", function() move_selection(-1) end, opts)
  vim.keymap.set("n", "<Down>", function() move_selection(1) end, opts)
  vim.keymap.set("n", "<Up>", function() move_selection(-1) end, opts)

  -- Enter to select current project
  vim.keymap.set("n", "<CR>", function()
    if state.selected_index >= 1 and state.selected_index <= #projects then
      open_project(projects[state.selected_index], winnr, saved_opts)
    end
  end, opts)

  -- Quit
  vim.keymap.set("n", "q", function()
    -- Wipe buffer first (triggers BufWipeout -> restore), then quit
    -- This ensures options are restored even if :qa is aborted
    vim.cmd("bwipeout")
    vim.cmd("qa")
  end, opts)
end

function M.open()
  local bufnr, winnr, saved_opts = create_buffer()
  vim.api.nvim_win_set_buf(winnr, bufnr)

  -- Initialize state
  state.selected_index = 1
  state.bufnr = bufnr
  state.winnr = winnr

  render(bufnr, winnr)
  setup_keymaps(bufnr, winnr, saved_opts)

  -- Re-render on window resize
  -- No group needed - buffer-local autocmd will auto-cleanup on BufWipeout
  vim.api.nvim_create_autocmd({ "VimResized", "WinResized" }, {
    buffer = bufnr,
    callback = function()
      -- Only re-render if the buffer is still displayed in a window
      local win = vim.fn.bufwinid(bufnr)
      if win ~= -1 then
        render(bufnr, win)
      end
    end,
  })

  -- Restore window options when buffer is closed
  -- Capture winnr and saved_opts in closure to avoid race conditions
  -- from subsequent M.open() calls overwriting global state
  vim.api.nvim_create_autocmd("BufWipeout", {
    buffer = bufnr,
    once = true,
    callback = function()
      restore_window_options(winnr, saved_opts)
    end,
  })
end

local function setup_autocmd()
  vim.api.nvim_create_autocmd("VimEnter", {
    group = vim.api.nvim_create_augroup("Launchpad", { clear = true }),
    callback = function()
      if M.config.auto_open and vim.fn.argc() == 0 then
        M.open()
      end
    end,
  })
end

function M.setup(opts)
  M.config = vim.tbl_deep_extend("force", M.config, opts or {})

  vim.api.nvim_create_user_command("Launchpad", function()
    M.open()
  end, { desc = "Open the Launchpad dashboard" })

  setup_autocmd()
end

return M
