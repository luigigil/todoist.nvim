# todoist.nvim

Todoist inside Neovim, powered by the `todoist` CLI.

This plugin is intentionally small: it shells out to `todoist` for everything, parses
CSV output into an in-memory cache, and lets you manage tasks.

## Features

- `:Todoist list [filter]` opens a picker of tasks
- Add tasks via `:Todoist add <task string>` (uses `todoist quick` syntax)
- Complete/delete/edit tasks from picker
- Optional sync-on-load
- Filter completion for `:Todoist list` based on your configured filters

## Requirements

- Neovim >= 0.11
- [`todoist` CLI](https://developer.todoist.com/sync/v9/#official-clients) installed and authenticated

Make sure `todoist` is available in your `$PATH`:

```sh
todoist --version
```

## Installation

### lazy.nvim

```lua
{
  "luigigil/todoist.nvim",
  dependencies = {
    "nvim-telescope/telescope.nvim",
    "nvim-lua/plenary.nvim",
  },
  config = function()
    require("todoist").setup({
      sync_on_load = true,
    })
  end,
}
```

### packer.nvim

```lua
use({
  "luigigil/todoist.nvim",
  requires = {
    "nvim-telescope/telescope.nvim",
    "nvim-lua/plenary.nvim",
  },
  config = function()
    require("todoist").setup({})
  end,
})
```

## Configuration

Defaults are defined in `lua/todoist/config.lua`.

```lua
require("todoist").setup({
  -- Run `todoist sync` during setup (default: true)
  sync_on_load = true,

  -- Shown as completion candidates for `:Todoist list <filter>` (default: {})
  filters = {
    "today",
    "tomorrow",
    "overdue",
    "#Work",
    "#Personal",
    "#Health",
    "@urgent",
  },

  -- Telescope options passed to `pickers.new` (default: {})
  telescope = {
    layout_strategy = "vertical",
    layout_config = {
      width = 0.8,
      height = 0.9,
      preview_height = 0.4,
    },
  },
})
```

## Usage

### Commands

All commands are exposed via a single user command:

- `:Todoist add <task string>`
  - Uses `todoist quick <task string>`
  - Example: `:Todoist add Buy milk tomorrow p2 @groceries`
- `:Todoist list [filter]`
  - Uses `todoist --csv list [--filter <filter>]`
  - Example: `:Todoist list today`
- `:Todoist sync`
  - Runs `todoist sync`
- `:Todoist complete <task_id>`
  - Runs `todoist close <task_id>`

### Telescope Picker Keymaps

Inside the picker (`:Todoist list`):

- `<CR>` show task details
- `<C-x>` complete selected task
- `<C-d>` delete selected task
- `<C-e>` edit selected task
- `<C-r>` refresh list

## Lua API

The module also exposes a small programmatic API (see `lua/todoist/init.lua`):

```lua
require("todoist").list("today")
require("todoist").add("Buy milk tomorrow p2")
require("todoist").sync()
```

## Troubleshooting

- "todoist CLI not found": ensure `todoist` is installed and in `$PATH`.
- Missing Telescope/Plenary: install `telescope.nvim` and `plenary.nvim`.
- Nothing shows up in the picker: try `:Todoist sync` and then `:Todoist list`.
  - Make sure your Todoist account has tasks matching the filter

## Development

There is no build step.

Headless load check:

```sh
nvim --headless \
  -u NONE \
  "+set rtp^=$PWD" \
  "+lua require('todoist').setup({sync_on_load=false})" \
  +qa
```

Optional tooling (not configured in this repo):

```sh
luacheck lua
stylua lua
```
