local M = {}
local has_nui, Popup = pcall(require, "nui.popup")

local keystrokes = {}
local popup = nil
local timer = nil
local last_wpm = -1

local function create_badge()
  if not has_nui then
    return
  end

  popup = Popup({
    enter = false,
    focusable = false,
    zindex = 50,
    position = {
      row = vim.o.lines - 4,
      col = vim.o.columns - 2,
    },
    size = { width = 6, height = 1 },
    relative = "editor",
    border = {
      padding = { left = 1, right = 1 },
      style = "rounded",
      text = { top = "WPM", top_align = "center" },
    },
    win_options = {
      winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder",
    },
  })
  popup:mount()
end

-- update position when on resize
local function update_position()
  if popup and popup.winid then
    popup:update_layout({
      position = {
        row = vim.o.lines - 4,
        col = vim.o.columns - 2,
      },
    })
  end
end

M.setup = function(opts)
  if not has_nui then
    vim.notify(
      "WPM plugin requires nui.nvim",
      vim.log.levels.ERROR,
      { title = "WPM Plugin" }
    )
    return
  end

  opts = vim.tbl_deep_extend("force", {
    interval = 10000, -- 10 seconds window
    threshold = 1,
    refresh_rate = 500,
  }, opts or {})

  if timer then
    timer:stop()
    timer:close()
  end

  local group = vim.api.nvim_create_augroup("WPMGroup", { clear = true })

  -- Track keystrokes
  vim.api.nvim_create_autocmd({ "TextChangedI", "TextChangedP" }, {
    group = group,
    callback = function()
      table.insert(keystrokes, vim.uv.now())
    end,
  })

  -- Handle Resizing
  vim.api.nvim_create_autocmd("VimResized", {
    group = group,
    callback = function()
      vim.schedule(update_position)
    end,
  })

  timer = vim.uv.new_timer()
  timer:start(0, opts.refresh_rate, vim.schedule_wrap(function()
    local now = vim.uv.now()
    local cutoff = now - opts.interval

    -- clean up old keystrokes
    while #keystrokes > 0 and keystrokes[1] < cutoff do
      table.remove(keystrokes, 1)
    end

    local wpm = math.floor((#keystrokes / 5) * (60000 / opts.interval))

    if wpm >= opts.threshold then
      if not popup then
        create_badge()
      end
      popup:show()

      -- Only update the buffer if the value actually changed
      if wpm ~= last_wpm then
        vim.api.nvim_buf_set_lines(
          popup.bufnr,
          0,
          -1,
          false,
          { string.format("󰌌  %d", wpm) }
        )
        last_wpm = wpm
      end
    elseif popup then
      popup:hide()
      last_wpm = -1
    end
  end))
end

return M
