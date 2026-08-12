-- Play audio files instead of loading their binary contents into a buffer.
-- Uses macOS's built-in `afplay` (no plugin/dependency). Opening a supported
-- file -- including from the file tree -- shows a tiny player and starts
-- playback; `p` replays, `s` stops.
--
-- afplay chooses its decoder from the file *extension*. Some assets are
-- mislabeled (e.g. real M4A/MP4 data with a `.aac` name), which afplay rejects.
-- When the direct attempt fails we retry via a temp copy named `.m4a`, which
-- afplay decodes fine.

local group = vim.api.nvim_create_augroup("audio", { clear = true })
local patterns = { "*.mp3", "*.aac", "*.m4a", "*.wav", "*.flac", "*.ogg", "*.opus" }
local uv = vim.uv or vim.loop
local job ---@type integer? -- id of the currently playing afplay job (one at a time)

local function stop()
  if job then
    vim.fn.jobstop(job)
    job = nil
  end
end

local function afplay(path, on_done)
  return vim.fn.jobstart({ "afplay", path }, { on_exit = on_done })
end

local function play(file)
  stop()
  local id
  id = afplay(file, function(_, code)
    if job ~= id then
      return -- a newer playback replaced us; don't touch its handle
    end
    if code == 0 then
      job = nil
    else
      -- Direct play failed (likely an extension/content mismatch). Retry via a
      -- temp copy named .m4a, which covers the common M4A-as-.aac case.
      local tmp = vim.fn.stdpath("cache") .. "/nvim-audio-relabel.m4a"
      uv.fs_copyfile(file, tmp)
      local pid
      pid = afplay(tmp, function()
        if job == pid then
          job = nil
        end
      end)
      job = pid
    end
  end)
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
