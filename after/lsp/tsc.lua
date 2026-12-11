-- lspconfig's tsc root_dir warns on every buffer in projects older than TypeScript 7; skip those silently.
local function has_typescript_7(root)
  if vim.fn.executable(vim.fs.joinpath(root, "node_modules/.bin/tsc")) == 0 then
    return false
  end
  local ok, lines = pcall(vim.fn.readfile, vim.fs.joinpath(root, "node_modules/typescript/package.json"))
  if not ok then
    return false
  end
  local decoded, package = pcall(vim.json.decode, table.concat(lines, "\n"))
  local major = decoded and tonumber(tostring(package.version):match "^(%d+)")
  return major ~= nil and major >= 7
end

return {
  cmd = function(dispatchers, config)
    local tsc = vim.fs.joinpath(config.root_dir, "node_modules/.bin/tsc")
    return vim.lsp.rpc.start({ tsc, "--lsp", "--stdio" }, dispatchers)
  end,
  root_dir = function(bufnr, on_dir)
    local root = vim.fs.root(bufnr, { { "package-lock.json", "yarn.lock", "pnpm-lock.yaml", "bun.lockb", "bun.lock" }, { ".git" } })
    if root and has_typescript_7(root) then
      on_dir(root)
    end
  end,
}
