-- Markdown-specific surrounding in mini.surround (pairs with gs* prefix):
-- - `gsaiwL` + link + <CR> : wrap word as [word](link)
-- - `gsdL`                 : remove markdown link wrapper
-- - `gsrLL` + link + <CR>  : replace markdown link target
vim.b.minisurround_config = {
  custom_surroundings = {
    L = {
      input = { '%[().-()%]%(.-%)' },
      output = function()
        local link = require('mini.surround').user_input 'Link: '
        return { left = '[', right = '](' .. link .. ')' }
      end,
    },
  },
}
