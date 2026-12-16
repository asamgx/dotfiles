-- Lean 4 language configuration
--
-- No LazyVim extra; handled by Julian/lean.nvim (needs nvim 0.12+)
--   Toolchain: elan (brew install elan-init), which picks the Lean version from
--     each project's lean-toolchain file. Don't install Homebrew's `lean` formula.
--   LSP: lean.nvim starts the Lean server itself (don't add leanls via Mason/lspconfig)
--   Infoview: opens beside .lean buffers, shows goals and messages at the cursor
--   Input: \alpha, \to, \forall ... expand to Unicode as you type
--   Keymaps (mappings = true, localleader = \):
--     \i toggle infoview   \<Tab> jump to infoview   \v infoview view options
--     \x add pin   \c clear pins   \s accept first suggestion
--     \\ show how to type the char under cursor   \r restart Lean server for file
--
-- New project: `lake new name math` (with Mathlib), then `lake exe cache get`
-- to download prebuilt Mathlib instead of compiling it.

return {
  {
    "Julian/lean.nvim",
    event = { "BufReadPre *.lean", "BufNewFile *.lean" },
    init = function()
      vim.g.lean_config = { mappings = true }
    end,
  },
}
