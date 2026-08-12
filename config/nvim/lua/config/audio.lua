-- Play audio files instead of loading their binary contents into a buffer.
-- Uses macOS's built-in `afplay` (no plugin/dependency). Opening a supported
-- file -- including from the file tree -- shows a tiny player and starts
-- playback; `p` replays, `s` stops.

local group = vim.api.nvim_create_augroup("audio", { clear = true })
local patterns = { "*.mp3", "*.aac", "*.m4a", "*.wav", "*.flac", "*.ogg", "*.opus" }
local job ---@type integer? -- id of the currently playing afplay job (one at a time)

local function stop()
  if job then
    vim.fn.jobstop(job)
    job = nil
  end
end

local function play(file)
  stop()
  local id
  id = vim.fn.jobstart({ "afplay", file }, {
    -- Only clear the handle if *this* job is still the current one. A killed
    -- previous job must not wipe the handle of the one that replaced it.
    on_exit = function()
      if job == id then
        job = nil
      end
    end,
  })
  job = id
end

vim.api.nvim_create_autocmd("BufReadCmd", {
  group = group,
  pattern = patterns,
  callback = function(ev)
    local buf = ev.buf
    local file = vim.fn.fnamemodify(ev.match, ":p") -- absolute path for afplay
    vim.bo[buf].buftype = "nofile" -- never treat it as a writable text file
    vim.bo[buf].modifiable = true
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
      "  ♪ " .. vim.fn.fnamemodify(file, ":t"),
      "",
      "  p  play / replay",
      "  s  stop",
    })
    vim.bo[buf].modifiable = false
    vim.keymap.set("n", "p", function() play(file) end, { buffer = buf, desc = "Play audio" })
    vim.keymap.set("n", "s", stop, { buffer = buf, desc = "Stop audio" })
    play(file) -- auto-play on open
  end,
})
