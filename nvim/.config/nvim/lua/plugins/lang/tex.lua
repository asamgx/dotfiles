-- LaTeX language configuration
--
-- Handled by extra: lazyvim.plugins.extras.lang.tex
--   LSP: texlab
--   Plugins: vimtex (not lazy-loaded, so Skim inverse search works)
--   Treesitter: latex, bibtex (latex highlighting is left to vimtex)
--   Keymaps: <localleader>l prefix (localleader = \)
--     \ll compile   \lv view in Skim (forward search)   \lt table of contents
--     \le errors    \lk stop   \lc clean aux files
--     Motions/objects: cse (change env), dse (delete env), ie/ae (env), ic/ac (command)
--
-- Overrides:
--   - Compile with Tectonic (brew install tectonic) instead of latexmk
--   - Recompile on every save (Tectonic has no continuous mode)
--   - View in Skim (brew install --cask skim) with SyncTeX
--       Inverse search (Cmd-Shift-click in Skim -> jump to line in nvim):
--       Skim > Settings > Sync > Preset: Custom
--         Command:   /opt/homebrew/bin/nvim
--         Arguments: --headless -c "VimtexInverseSearch %line '%file'"
--   - Soft wrap + spell check in tex/bib buffers (zg = add word, z= = suggestions)
--   - harper-ls grammar/style checks for tex + markdown only
--     (spelling + rules that misfire on tech names are off; see linters below)
return {
  {
    "lervag/vimtex",
    init = function()
      vim.g.vimtex_compiler_method = "tectonic"
      vim.g.vimtex_view_method = "skim"
      vim.g.vimtex_view_skim_sync = 1 -- forward search after each successful compile
      vim.g.vimtex_view_skim_activate = 0 -- don't steal focus from the terminal

      local group = vim.api.nvim_create_augroup("user_tex", { clear = true })

      vim.api.nvim_create_autocmd("FileType", {
        group = group,
        pattern = { "tex", "bib" },
        callback = function()
          vim.opt_local.wrap = true
          vim.opt_local.spell = true
          vim.opt_local.spelllang = "en_us"
        end,
      })

      vim.api.nvim_create_autocmd("BufWritePost", {
        group = group,
        pattern = "*.tex",
        callback = function()
          vim.cmd("silent! VimtexCompile")
        end,
      })
    end,
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        harper_ls = {
          filetypes = { "tex", "markdown" },
          settings = {
            ["harper-ls"] = {
              linters = {
                SpellCheck = false, -- Neovim's spell handles spelling
                LongSentences = false, -- noisy on comma-separated skill lists
                OrthographicConsistency = false, -- flags tech names (Next.js, Datadog)
                SplitWords = false, -- flags tech names (scikit-learn)
                Excellent = false, -- "very good" -> "excellent" (fixed grade names)
              },
            },
          },
        },
      },
    },
  },
}
