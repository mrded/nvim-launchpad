# nvim-launchpad

A minimal Neovim startup dashboard for quickly jumping into your favourite projects.

```
Launchpad

[1] dotfiles        ~/dotfiles
[2] nvim            ~/dotfiles/nvim
[3] work            ~/dev/work

[q] Quit
```

## Requirements

- Neovim 0.11+

## Installation

Add the following to your Neovim config (e.g. `~/.config/nvim/init.lua`):

```lua
vim.pack.add("mrded/nvim-launchpad")

require("launchpad").setup({
  projects = {
    { name = "dotfiles", path = "~/dotfiles" },
    { name = "nvim",     path = "~/dotfiles/nvim" },
    { name = "work",     path = "~/dev/work" },
  },
  -- Automatically open the dashboard when Neovim is started without
  -- file or directory arguments (e.g. just running `nvim`).
  auto_open = true,
})
```

With `auto_open = true`, Launchpad will open automatically when you run `nvim` with no arguments. If you open Neovim with a specific file or directory, it will not interfere.

## Usage

### Keymaps (inside the dashboard)

| Key     | Action                          |
|---------|---------------------------------|
| `1`–`9` | Open the corresponding project  |
| `q`     | Quit Neovim (`:qa`)             |

### Commands

| Command      | Description                  |
|--------------|------------------------------|
| `:Launchpad` | Open the Launchpad dashboard |

### Lua API

```lua
require("launchpad").open()   -- open the dashboard programmatically
```
