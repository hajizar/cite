local M = {}

local defaults = {
  keymap = "<leader>ac",
  format = function(path, start_line, end_line)
    if not start_line then
      return ("@%s"):format(path)
    end

    if start_line == end_line then
      return ("@%s#L%d"):format(path, start_line)
    end

    return ("@%s#L%d-%d"):format(path, start_line, end_line)
  end,
}

local config = vim.deepcopy(defaults)

local function notify(message, level)
  vim.notify(message, level or vim.log.levels.INFO)
end

local function current_path()
  local path = vim.api.nvim_buf_get_name(0)

  if path == "" then
    return nil
  end

  return vim.fn.fnamemodify(path, ":.")
end

local function yank_text(text)
  vim.fn.setreg('"', text)

  return pcall(vim.fn.setreg, "+", text)
end

local function cite_range(start_line, end_line)
  local path = current_path()

  if not path then
    notify("Current buffer is not backed by a file", vim.log.levels.ERROR)
    return
  end

  local ref = config.format(path, start_line, end_line)

  local clipboard_ok = yank_text(ref)

  if clipboard_ok then
    notify(ref, vim.log.levels.INFO)
    return
  end

  notify(ref .. " (clipboard unavailable)", vim.log.levels.WARN)
end

local function cite_current_line()
  local line = vim.api.nvim_win_get_cursor(0)[1]
  cite_range(line, line)
end

local function cite_selection()
  vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)

  vim.schedule(function()
    local start_pos = vim.api.nvim_buf_get_mark(0, "<")
    local end_pos = vim.api.nvim_buf_get_mark(0, ">")

    if start_pos[1] == 0 or end_pos[1] == 0 then
      notify("No visual selection found", vim.log.levels.ERROR)
      return
    end

    local start_line = math.min(start_pos[1], end_pos[1])
    local end_line = math.max(start_pos[1], end_pos[1])

    cite_range(start_line, end_line)
  end)
end

function M.setup(opts)
  config = vim.tbl_deep_extend("force", vim.deepcopy(defaults), opts or {})

  vim.keymap.set("n", config.keymap, cite_current_line, {
    desc = "Cite current line",
    silent = true,
  })

  vim.keymap.set("x", config.keymap, cite_selection, {
    desc = "Cite selection",
    silent = true,
  })
end

return M
