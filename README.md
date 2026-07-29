# cite.nvim

Neovim plugin for yanking file references that AI coding tools understand.

## Setup

```lua
require("cite").setup({
  keymap = "<leader>ac",
})
```

## Custom Format

```lua
require("cite").setup({
  keymap = "<leader>ac",
  format = function(path, start_line, end_line)
    if start_line == end_line then
      return ("@%s#L%d"):format(path, start_line)
    end

    return ("@%s#L%d-%d"):format(path, start_line, end_line)
  end,
})
```
