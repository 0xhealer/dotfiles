-- [[ Snippets ]]
-- Type a trigger word, then <C-j> to expand. <Tab>/<S-Tab> jump between placeholders.
-- Body uses LSP snippet syntax: $1, ${1:default}, $0 = final cursor position.
-- A body can also be a function returning that string, for dynamic text.
-- See `:help vim.snippet`.

local snippets = {
  rust = {
    main = 'fn main() {\n\t$0\n}',
    test = '#[cfg(test)]\nmod tests {\n\tuse super::*;\n\n\t#[test]\n\tfn $1() {\n\t\t$0\n\t}\n}',
    derive = '#[derive(Debug, Clone, PartialEq)]',
    ['impl'] = 'impl $1 {\n\t$0\n}',
    pstruct = '#[derive(Debug, Clone)]\npub struct $1 {\n\t$0\n}',
    ['fn'] = 'fn $1($2) -> $3 {\n\t$0\n}',
    match = 'match $1 {\n\t$2 => $0,\n\t_ => {}\n}',
    iflet = 'if let Some($1) = $2 {\n\t$0\n}',
    dbg = 'dbg!($0);',
    pl = 'println!("$1"$0);',
  },
  go = {
    main = 'package main\n\nfunc main() {\n\t$0\n}',
    iferr = 'if err != nil {\n\treturn $0err\n}',
  },
  c = {
    main = 'int main(void) {\n\t$0\n\n\treturn 0;\n}',
    ['for'] = 'for (size_t $1 = 0; $1 < $2; ++$1) {\n\t$0\n}',
    guard = function()
      local stem = vim.fn.expand('%:t:r'):gsub('[^%w]', '_'):upper()
      return ('#ifndef %s_H\n#define %s_H\n\n$0\n\n#endif // %s_H'):format(stem, stem, stem)
    end,
  },
  python = {
    main = "def main() -> int:\n    $0\n    return 0\n\n\nif __name__ == '__main__':\n    raise SystemExit(main())",
    class = 'class $1:\n    def __init__(self, $2):\n        self.$2 = $2',
    dataclass = '@dataclass\nclass $1:\n    $0',
  },
}

-- Extra snippets, ported from togglebyte/nvim UltiSnips (trigger names kept; bodies written here).
local cmt = '-- ----------------------------------------\n-- $1\n-- ----------------------------------------\n$0'
local slash_cmt = '// ----------------------------------------\n// $1\n// ----------------------------------------\n$0'
local hash_cmt = '# ----------------------------------------\n# $1\n# ----------------------------------------\n$0'
local extra = {
  all = {
    license = function()
      local year = os.date '%Y'
      return ('Copyright (c) %s $1\n\nPermission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:\n\nThe above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.\n\nTHE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.\n$0'):format(year)
    end,
  },
  rust = {
    cmt = slash_cmt,
    new = 'pub fn new($1) -> Self {\n\tSelf { $0 }\n}',
    struct = 'struct $1 {\n\t$2\n}\n\nimpl $1 {\n\tpub fn new($3) -> Self {\n\t\tSelf { $0 }\n\t}\n}',
    drop = 'impl Drop for $1 {\n\tfn drop(&mut self) {\n\t\t$0\n\t}\n}',
    impit = 'impl Iterator for $1 {\n\ttype Item = $2;\n\n\tfn next(&mut self) -> Option<Self::Item> {\n\t\t$0\n\t}\n}',
    from = 'impl From<$1> for $2 {\n\tfn from(value: $1) -> Self {\n\t\t$0\n\t}\n}',
    deref = 'impl std::ops::Deref for $1 {\n\ttype Target = $2;\n\n\tfn deref(&self) -> &Self::Target {\n\t\t$0\n\t}\n}',
    derefmut = 'impl std::ops::DerefMut for $1 {\n\tfn deref_mut(&mut self) -> &mut Self::Target {\n\t\t$0\n\t}\n}',
    debug = 'impl std::fmt::Debug for $1 {\n\tfn fmt(&self, f: &mut std::fmt::Formatter<\'_>) -> std::fmt::Result {\n\t\t$0\n\t}\n}',
    display = 'impl std::fmt::Display for $1 {\n\tfn fmt(&self, f: &mut std::fmt::Formatter<\'_>) -> std::fmt::Result {\n\t\twrite!(f, "$0")\n\t}\n}',
    default = 'impl Default for $1 {\n\tfn default() -> Self {\n\t\t$0\n\t}\n}',
    index = 'impl std::ops::Index<$1> for $2 {\n\ttype Output = $3;\n\n\tfn index(&self, index: $1) -> &Self::Output {\n\t\t$0\n\t}\n}',
    indexmut = 'impl std::ops::IndexMut<$1> for $2 {\n\tfn index_mut(&mut self, index: $1) -> &mut Self::Output {\n\t\t$0\n\t}\n}',
    testmod = '#[cfg(test)]\nmod tests {\n\tuse super::*;\n\n\t$0\n}',
    bench = '#[bench]\nfn $1(b: &mut test::Bencher) {\n\tb.iter(|| {\n\t\t$0\n\t});\n}',
    epl = 'eprintln!("$1"$0);',
  },
  c = {
    inc = '#include <$0>',
    pl = 'printf("$0\\n");',
    cmt = slash_cmt,
  },
  python = {
    cmt = hash_cmt,
    init = 'def __init__(self, *args, **kwargs):\n    $0',
    pp = 'print($0)',
    ipdb = 'import ipdb; ipdb.set_trace()',
  },
  go = { cmt = slash_cmt },
  lua = {
    cmt = cmt,
    pp = 'print(vim.inspect($0))',
    func = 'function $1($2)\n\t$0\nend',
  },
  markdown = { title = '# $1' },
}
for ft, tbl in pairs(extra) do
  snippets[ft] = vim.tbl_extend('keep', snippets[ft] or {}, tbl) -- your own entries above win
end

vim.keymap.set('i', '<C-j>', function()
  local col = vim.fn.col '.' - 1
  local word = vim.api.nvim_get_current_line():sub(1, col):match '[%w_]+$'
  local body = word and ((snippets[vim.bo.filetype] or {})[word] or (snippets.all or {})[word])
  if not body then
    return
  end
  if type(body) == 'function' then
    body = body()
  end
  local row = vim.fn.line '.' - 1
  vim.api.nvim_buf_set_text(0, row, col - #word, row, col, {})
  vim.snippet.expand(body)
end, { desc = 'Expand snippet' })
