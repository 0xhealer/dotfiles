-- :Compile  runs `cargo check`, keeps only the errors in the quickfix list, opens it when there are any and
-- prints "E: n | W: n". The list reads like rustc's own output: `file|39 col 13 error 282| message` followed by the
-- source snippet lines (`||  39 | let udp = ...`), in a 12 line window at the bottom. Rewritten for this config.
-- Rust files only: <leader>cc is taken (agentic), so the key is <leader>cm (make/check).
local function compile()
  vim.notify('cargo check...', vim.log.levels.INFO)
  vim.cmd 'silent make! check'
  vim.cmd 'redraw!'
  local errors, warnings, keep, collecting = 0, 0, {}, false
  for _, item in ipairs(vim.fn.getqflist()) do
    local located = item.lnum > 0 -- "aborting due to ..." style summary lines have no location, they are not new errors
    if item.type == 'W' then
      if located then
        warnings = warnings + 1
      end
      collecting = false
    elseif item.type == 'E' and located then
      errors, collecting = errors + 1, true
    end
    if collecting then
      keep[#keep + 1] = item
    end
  end
  vim.fn.setqflist(keep, 'r')
  if errors > 0 then
    vim.cmd 'botright copen 12'
    vim.wo.wrap = false
    vim.wo.winfixheight = true
    vim.cmd 'wincmd p'
    vim.cmd 'cfirst'
  else
    vim.cmd 'cclose'
  end
  vim.api.nvim_echo({ { ('E: %d | W: %d'):format(errors, warnings) } }, false, {})
end

local group = vim.api.nvim_create_augroup('user-rust-tools', { clear = true })
vim.api.nvim_create_autocmd('FileType', {
  group = group,
  pattern = 'rust',
  callback = function(args)
    vim.bo[args.buf].makeprg = 'cargo'
    -- error[E0282]: msg / warning: msg start an entry, the ` --> file:line:col` line gives its location and every other
    -- line (snippet, ^^^ markers, help) is kept as a plain line under it
    vim.bo[args.buf].errorformat = table.concat({
      '%Eerror[E%n]: %m',
      '%Eerror: %m',
      '%Wwarning: %m',
      '%C%*\\s--> %f:%l:%c',
      '%+G%.%#',
    }, ',')
    vim.keymap.set('n', '<leader>cm', compile, { buffer = args.buf, desc = 'cargo check (errors to quickfix)' })
  end,
})
vim.api.nvim_create_user_command('Compile', compile, { desc = 'cargo check, errors only in quickfix' })
