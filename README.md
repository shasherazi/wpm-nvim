# wpm-nvim

wpm-nvim is a neovim plugin that shows a WPM counter at the bottom right corner
of the window. it is also my first ever neovim plugin, so dont expect it to be
perfect lol

![screenshot of the plugin](./imgs/screenshot.png)

## Installation

install it with your favorite plugin manager. for example, with `lazy.nvim`:

```lua
return {
  "shasherazi/wpm-nvim",
  dependencies = { "MunifTanjim/nui.nvim" },

  config = function()
    local wpm = require("wpm")
    wpm.setup({
      interval = 10000,
      threshold = 1,
      refresh_rate = 500,
    })
  end,
}
```

## Configuration

| config option | description                                | default value |
| ------------- | ------------------------------------------ | ------------- |
| interval      | the duration over which the wpm is counted | 10000         |
| threshold     | threshold wpm to show the wpm badge        | 1             |
| refresh_rate  | how often to update the badge              | 500           |
