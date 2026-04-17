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

### vim.pack (built-in, recommended)

Add the following to your Neovim config (e.g. `~/.config/nvim/init.lua`):

```lua
vim.pack.add("mrded/nvim-launchpad")
```

Then call `setup()` with your projects:

```lua
require("launchpad").setup({
  projects = {
    { name = "dotfiles", path = "~/dotfiles" },
    { name = "nvim",     path = "~/dotfiles/nvim" },
    { name = "work",     path = "~/dev/work" },
  },
  auto_open = true,
})
```

### lazy.nvim

```lua
{
  "mrded/nvim-launchpad",
  config = function()
    require("launchpad").setup({
      projects = {
        { name = "dotfiles", path = "~/dotfiles" },
        { name = "nvim",     path = "~/dotfiles/nvim" },
        { name = "work",     path = "~/dev/work" },
      },
      auto_open = true,
    })
  end,
}
```

### packer.nvim

```lua
use {
  "mrded/nvim-launchpad",
  config = function()
    require("launchpad").setup({
      projects = {
        { name = "dotfiles", path = "~/dotfiles" },
        { name = "nvim",     path = "~/dotfiles/nvim" },
        { name = "work",     path = "~/dev/work" },
      },
      auto_open = true,
    })
  end,
}
```

## Configuration

```lua
require("launchpad").setup({
  -- List of projects to display (up to 9).
  -- Each entry requires a `name` (display label) and a `path` (directory).
  projects = {
    { name = "dotfiles", path = "~/dotfiles" },
    { name = "nvim",     path = "~/dotfiles/nvim" },
  },

  -- Automatically open Launchpad on startup when Neovim is launched
  -- with no file arguments. Default: false.
  auto_open = true,
})
```

## Usage

### Keymaps (inside the dashboard)

| Key   | Action                          |
|-------|---------------------------------|
| `1`–`9` | Open the corresponding project |
| `q`   | Quit Neovim (`:qa`)             |

### Commands

| Command       | Description                   |
|---------------|-------------------------------|
| `:Launchpad`  | Open the Launchpad dashboard  |

### Lua API

```lua
require("launchpad").open()   -- open the dashboard programmatically
```
