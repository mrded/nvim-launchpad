local M = {}

M.config = {
  projects = {},
  auto_open = false,
}

local function create_buffer()
  local bufnr = vim.api.nvim_create_buf(false, true)
  vim.bo[bufnr].buftype = "nofile"
  vim.bo[bufnr].bufhidden = "wipe"
  vim.bo[bufnr].swapfile = false
  vim.bo[bufnr].buflisted = false

  local winnr = vim.api.nvim_get_current_win()
  vim.wo[winnr].number = false
  vim.wo[winnr].relativenumber = false
  vim.wo[winnr].signcolumn = "no"
  vim.wo[winnr].cursorline = false

  return bufnr, winnr
end

local function render(bufnr, winnr)
  local projects = M.config.projects

  local lines = {}
  table.insert(lines, "Launchpad")
  table.insert(lines, "")

  for i, project in ipairs(projects) do
    if i > 9 then break end
    local entry = string.format("[%d] %-14s %s", i, project.name, project.path)
    table.insert(lines, entry)
  end

  table.insert(lines, "")
  table.insert(lines, "[q] Quit")

  -- Center content vertically
  local win_height = vim.api.nvim_win_get_height(winnr)
  local content_height = #lines
  local top_padding = math.max(0, math.floor((win_height - content_height) / 2))

  local padded = {}
  for _ = 1, top_padding do
    table.insert(padded, "")
  end
  for _, line in ipairs(lines) do
    table.insert(padded, line)
  end

  vim.bo[bufnr].modifiable = true
  vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, padded)
  vim.bo[bufnr].modifiable = false

  -- Highlight the title
  local title_line = top_padding -- 0-indexed
  vim.api.nvim_buf_add_highlight(bufnr, -1, "Title", title_line, 0, -1)
end

local function open_project(project)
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
end

local function setup_keymaps(bufnr)
  local opts = { buffer = bufnr, silent = true, nowait = true }

  for i, project in ipairs(M.config.projects) do
    if i > 9 then break end
    vim.keymap.set("n", tostring(i), function()
      open_project(project)
    end, opts)
  end

  vim.keymap.set("n", "q", function()
    vim.cmd("qa")
  end, opts)
end

function M.open()
  local bufnr, winnr = create_buffer()
  vim.api.nvim_win_set_buf(winnr, bufnr)
  render(bufnr, winnr)
  setup_keymaps(bufnr)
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
