# Changelog

Changes that need follow-up steps on the other machines (`air`, `mini`, `pro`), newest first.
Each entry lists what changed and what to run on every machine that hasn't done it yet.
"Done on" tracks progress per machine; a machine with steps still open is listed as
`**machine**: all except step N (reason)`.

## 2026-12-25 — AeroSpace 0.23: native tabs count as one window

Done on: **pro**, **mini**.

### What changed in the repo

- `aerospace.toml` sets `experimental-native-tabs = true`, so tabs in Ghostty and Finder no longer
  take up a tile each. It needs AeroSpace 0.22 or later; older versions don't know the option.
- `aerospace.toml` moves to `config-version = 2`, with `persistent-workspaces` listed explicitly. On
  version 1, the new AeroSpace shows a warning icon in the menu bar.
- Ghostty: `cmd+shift+t` opens a new tab (`cmd+t` is the quick terminal). This part only needs a
  pull and a Ghostty config reload (`cmd+shift+,`).

### Steps for each machine

1. **Upgrade AeroSpace.** If Homebrew refuses the untrusted tap, run the `brew trust` line first:

   ```sh
   # brew trust --cask nikitabobko/tap/aerospace
   brew update
   if brew list --cask aerospace &>/dev/null; then brew upgrade --cask nikitabobko/tap/aerospace; fi
   ```

2. **Restart AeroSpace** if it is running (skip on a machine that doesn't use it). Reloading the config
   isn't enough. The restart can move every window to one workspace, so ask the user first. If
   macOS asks for Accessibility permission again, the user has to approve it:

   ```sh
   if pgrep -xq AeroSpace; then
     osascript -e 'quit app "AeroSpace"'
     while pgrep -xq AeroSpace; do sleep 0.5; done
     open -a AeroSpace
   fi
   ```

3. **Verify:**

   ```sh
   brew list --cask --versions aerospace   # 0.22 or later
   aerospace --version                     # if running: client and server match
   aerospace reload-config --dry-run --no-gui && echo ok   # if running
   ```

## 2026-12-24 — Private companion repo, machine guide for agents

Done on: **mini**, **pro**.

### What changed in the repo

- `claude/.claude/CLAUDE.md` points agents to `~/.config/dotfiles/machines.md`, which comes from the
  private repo `asamgx/dotfiles-private` along with SSH host entries for my machines.
- `leak-patterns` moves to the private repo too, replacing the copy in step 5 of the 2026-10-17 entry.
- `automode.local.json` moves there too, in a `work` package, replacing the copy in step 6 of that entry.
- `README.md`, `AGENTS.md` and `CLAUDE.md` say what belongs in which repo.

### Steps for each machine

1. **Clone and link the private repo** (stow stops if a real file is in the way; move it aside first):

   ```sh
   [ -d ~/dotfiles-private ] || git clone git@github.com:asamgx/dotfiles-private.git ~/dotfiles-private
   mkdir -p ~/.ssh && chmod 700 ~/.ssh
   stow -d ~/dotfiles-private -t ~ --no-folding agents ssh
   ```

2. **Leak patterns.** On **pro**, which has the only copy, move it into the private repo, then commit and push that repo:

   ```sh
   f=.config/dotfiles/leak-patterns
   [ -L ~/$f ] || mv -n ~/$f ~/dotfiles-private/agents/$f
   stow -d ~/dotfiles-private -t ~ --no-folding agents
   git -C ~/dotfiles-private add agents/$f && git -C ~/dotfiles-private status -s
   ```

   On the others, once pro has pushed:

   ```sh
   git -C ~/dotfiles-private pull --ff-only && stow -d ~/dotfiles-private -t ~ --no-folding agents
   test -s ~/.config/dotfiles/leak-patterns && echo ok
   ```

3. **Work auto-mode rules (work machines only).** On **pro**, check the file has no tokens or passwords, then
   move it into the private repo, and commit and push that repo:

   ```sh
   f=.claude/automode.local.json
   mkdir -p ~/dotfiles-private/work/.claude
   [ -L ~/$f ] || mv -n ~/$f ~/dotfiles-private/work/$f
   stow -d ~/dotfiles-private -t ~ --no-folding work
   git -C ~/dotfiles-private add work/$f && git -C ~/dotfiles-private status -s
   ```

   On other work machines, once pro has pushed, pull and stow `work`, then add the alias from step 6 of the
   2026-10-17 entry to `~/.zshrc.local`:

   ```sh
   git -C ~/dotfiles-private pull --ff-only && stow -d ~/dotfiles-private -t ~ --no-folding work
   zsh -ic 'alias claude'   # verify, after adding the alias
   ```

4. **Add this line to `~/.ssh/config`** if it's missing, above the first `Host` block (below OrbStack's
   `Include`, if present):

   ```
   Include ~/.ssh/config.d/*.conf
   ```

5. **Verify:**

   ```sh
   head -3 ~/.config/dotfiles/machines.md
   ssh -G mini | grep -E '^(hostname|user) '
   ```

## 2026-12-23 — macOS 27: update Xcode and the Command Line Tools

Done on: **pro**.

### What changed in the repo

- Nothing; this is a machine-only fix. After the upgrade to macOS 27, `brew upgrade` tried to rebuild
  `pkgconf` (built on macOS 26) and failed: Homebrew refuses an Xcode or Command Line Tools older
  than the OS. It checks both, even though only the Command Line Tools are the active toolchain.

### Steps for each machine

Only for a machine already on macOS 27 (`sw_vers -productVersion`). On an older macOS, leave this
entry open and come back after the upgrade.

1. **Check what is outdated.** Skip step 2 or 3 if that tool already shows 27 or later:

   ```sh
   brew config | grep -E '^(macOS|CLT|Xcode):'
   ```

2. **Update the Command Line Tools** (user-run, needs `sudo`). Try System Settings > General >
   Software Update first. If it offers nothing, reinstall them; the folder has to go first because
   `xcode-select --install` stops when it finds an existing copy, however old:

   ```sh
   sudo rm -rf /Library/Developer/CommandLineTools
   sudo xcode-select --install   # click Install in the popup and wait for it to finish
   ```

3. **Update Xcode and accept its license** (user-run, needs `sudo`; large download). `DEVELOPER_DIR`
   is needed because `xcodebuild` doesn't work with the Command Line Tools active:

   ```sh
   mas upgrade 497799835   # or the App Store
   sudo DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild -license accept
   ```

4. **Rebuild pkgconf if it is installed, then verify:**

   ```sh
   if brew list pkgconf &>/dev/null; then brew reinstall pkgconf; fi
   xcode-select -p   # /Library/Developer/CommandLineTools
   brew config | grep -E '^(CLT|Xcode):'   # both 27 or later
   brew doctor 2>&1 | grep -iE 'xcode|command line tools|pkgconf'   # prints nothing
   ```

## 2026-12-16 — Lean 4: elan from Homebrew, lean.nvim

Done on: **pro**, **mini** (also needed `brew upgrade neovim`: mini was on 0.11, lean.nvim needs 0.12+).

### What changed in the repo

- `_brew_pro/Brewfile`: `elan-init` (Lean's toolchain manager) and `resvg`. Homebrew's elan
  puts `elan`, `lean` and `lake` in `/opt/homebrew/bin`, so nothing goes in the shell config (the
  curl installer would append `source ~/.elan/env` to the stowed `.zprofile`). elan picks each
  project's Lean version from its `lean-toolchain` file; don't install Homebrew's `lean` formula.
- `nvim/.config/nvim/lua/plugins/lang/lean.lua`: Julian/lean.nvim (needs nvim 0.12+). It starts
  the Lean server itself, so don't add `leanls` through Mason. `resvg` lets its infoview draw
  ProofWidgets SVGs inline in Ghostty; without it only those pictures are missing.

### Steps for each machine

1. **Install elan and resvg, then set the default toolchain** (downloads Lean the first time):

   ```sh
   for f in elan-init resvg; do brew list "$f" &>/dev/null || brew install "$f"; done
   elan default leanprover/lean4:stable
   which lean && lean --version   # /opt/homebrew/bin/lean, Lean (version 4.x ...)
   ```

2. **Install lean.nvim** at the commit pinned in `lazy-lock.json`:

   ```sh
   nvim --headless "+Lazy! restore lean.nvim" +qa
   ls ~/.local/share/nvim/lazy/lean.nvim/lua/lean   # verify
   ```

3. **Record the packages in this machine's Brewfile** (check `brewsync doctor` names the right
   machine first):

   ```sh
   brewsync doctor && brewsync dump
   grep -E '"(elan-init|resvg)"' ~/Brewfile   # verify
   ```

## 2026-11-27 — `cswap` package: claude-swap account per Claude model

Done on: **pro**. **mini**: step 1 only (claude-swap isn't set up on mini, so steps 2–3 don't apply).

### What changed in the repo

- New stow package `cswap` with two scripts in `~/.local/bin`, run inside a Claude Code session
  (`! cs-fable`, `! cs-opus`) when switching models:
  - `cs-fable`: sets `autoswitch.model Fable`, restarts the menu bar so its auto-switch reads it, and
    moves the login to an account with Fable left, preferring accounts other than the main one.
  - `cs-opus`: unsets `autoswitch.model`, restarts the menu bar, and moves the login to the
    usable non-main account whose weekly limit resets soonest.
  - Both pick in the order `priority-consume-first` uses within a tier (soonest weekly reset),
    so auto-switch doesn't move the login again right after.
- The main account (kept as the last resort) is `CSWAP_MAIN_ACCOUNT`, default slot 1. Set it in
  `~/.zshrc.local` on a machine where the main account sits in another slot.
- Account priorities and the auto-switch strategy are per-machine claude-swap data, not stowed
  files; step 2 sets them.

### Steps for each machine

1. **Stow the package** (needs `jq`, already in every Brewfile):

   ```sh
   cd ~/dotfiles && stow cswap
   ls -l ~/.local/bin/cs-fable ~/.local/bin/cs-opus   # both link into ~/dotfiles/cswap
   ```

2. **Keep the main account as the last resort.** Only on a machine with claude-swap set up; check
   which slot is the main account first (`cswap list`). Give every *other* slot priority 10
   (example for main = 1 with slots 2 and 3), then set the strategy. Safe to re-run:

   ```sh
   command -v cswap >/dev/null && cswap list
   cswap priority 2 10 && cswap priority 3 10
   cswap config set autoswitch.strategy priority-consume-first
   cswap priority && cswap config get autoswitch.strategy   # verify
   ```

3. **Start in Opus mode** (also restarts the menu bar if it runs, so it picks up step 2):

   ```sh
   cs-opus
   ```

## 2026-11-27 — Drop thefuck and Homebrew python@3.13, safer `please`, git autocorrect

Done on: **pro**. **mini** (python@3.13 kept: liblqr and shared-mime-info still depend on it).

### What changed in the repo

- **thefuck is gone** (never used, unmaintained since 2022). Its `eval $(thefuck --alias)` started
  Python on every shell, about half of startup time: 0.15s down to 0.10s.
- `please` is now a function using `eval "sudo $(fc -ln -1)"`, so the previous command keeps its quotes,
  pipes and globs. The old alias split it on spaces, so `touch "my file"` became two files.
- `.gitconfig`: `help.autocorrect = prompt` offers the closest git subcommand on a typo.
- **Homebrew python@3.13 is gone too.** thefuck was its only formula dependent. VS Code's
  `python.defaultInterpreterPath` pointed at `/opt/homebrew/bin/python3.13`; it's removed, and the Python
  extension now discovers interpreters itself (uv's `~/.local/bin/python3`, project `.venv`s). On pro, the
  only venvs built on it belonged to unused projects and were deleted. They're uv projects with
  `uv.lock`, so `uv sync` recreates them when needed.

### Steps for each machine

1. **Find venvs built on Homebrew's python@3.13.** Removing it breaks them (`bad interpreter`). Delete
   those you don't need; `uv sync` (or `uv venv`) rebuilds a project's venv on a uv Python later:

   ```sh
   find ~/code -maxdepth 5 -name node_modules -prune -o -name pyvenv.cfg -print 2>/dev/null |
     while read f; do grep -q '^home = .*python@3.13' "$f" && echo "${f%/pyvenv.cfg}"; done
   ```

2. **Uninstall thefuck, then python@3.13** if nothing else depends on it:

   ```sh
   brew list thefuck &>/dev/null && brew uninstall thefuck
   [ -d ~/.config/thefuck ] && mv ~/.config/thefuck ~/.Trash/thefuck-$(date +%Y%m%d)
   if brew list python@3.13 &>/dev/null && [ -z "$(brew uses --installed python@3.13)" ]; then
     brew uninstall python@3.13
   fi
   brewsync doctor && brewsync dump
   ```

## 2026-11-27 — Real TERM values, unique PATH, drop azure-cli and pipx

Done on: **pro**: all except step 3 (tmux restart left to the user, it closes open sessions). **mini**: all except step 3 (same reason).

### What changed in the repo

- **`.zshrc` no longer forces `TERM=xterm-256color`.** Ghostty's `xterm-ghostty` and tmux's own value now
  reach programs, which fixes italics, undercurl and key handling in nvim/tmux. tmux sets
  `default-terminal "tmux-256color"` with `terminal-features ',xterm*:RGB'`. It used to be
  `screen-256color`, then overridden by `"${TERM}"`.
- New `ssh()` wrapper in `.zshrc`: sends `TERM=xterm-256color` to remote hosts when the local TERM is
  `xterm-ghostty` or `tmux*`, since servers often lack terminfo for those.
- `.zshenv` has `typeset -U path PATH`. Nested login shells (tmux panes) went from 39 PATH entries with
  10 duplicates to 25.
- zsh-syntax-highlighting and zsh-history-substring-search (plus their key bindings) are now sourced at
  the end of `.zshrc`, as their docs require.
- `GOROOT` is no longer exported. Go finds its own install, and `$GOROOT/bin` duplicated
  `/opt/homebrew/bin/go`.
- Azure is gone: azure-cli was deleted from homebrew/core and is no longer used. The `az*` aliases and
  `$azure` in `starship.toml` are removed. pipx is gone too; `uv tool` replaces it.
- `brew uninstall azure-cli` autoremoved `pkgconf` (pkg-config, needed by Rust/npm/cgo native builds).
  It's now installed explicitly and in the pro Brewfile.

### Steps for each machine

1. **Install Ghostty's terminfo into `~/.terminfo`**, so `xterm-ghostty` still resolves when `TERMINFO`
   isn't set (sudo, cron, scripts). Uses Homebrew's ncurses `tic`; macOS's own is too old for this entry:

   ```sh
   if ! env -i HOME=$HOME TERM=xterm-ghostty /usr/bin/tput colors &>/dev/null; then
     brew list ncurses &>/dev/null || brew install ncurses
     infocmp -x xterm-ghostty > /tmp/xterm-ghostty.src   # run from a Ghostty window
     /opt/homebrew/opt/ncurses/bin/tic -x -o ~/.terminfo /tmp/xterm-ghostty.src
   fi
   env -i HOME=$HOME TERM=xterm-ghostty /usr/bin/tput colors   # should print 256
   ```

2. **Uninstall azure-cli and pipx**, keeping pkgconf. Log out of Azure first to clear its cached tokens:

   ```sh
   brew install pkgconf
   if command -v az &>/dev/null; then az logout 2>/dev/null; az account clear 2>/dev/null; brew uninstall azure-cli; fi
   [ -d ~/.azure ] && mv ~/.azure ~/.Trash/azure-$(date +%Y%m%d)
   pipx list --short 2>/dev/null   # must say nothing is installed before removing
   brew list pipx &>/dev/null && brew uninstall pipx
   [ -d ~/.local/pipx ] && mv ~/.local/pipx ~/.Trash/pipx-$(date +%Y%m%d)
   brewsync doctor && brewsync dump
   ```

3. **Restart tmux** so the new `default-terminal` applies (it's read when the server starts), then check:

   ```sh
   tmux kill-server   # closes all sessions; save work first
   tmux new -d -s check 'echo $TERM > /tmp/tmux-term'; sleep 1; cat /tmp/tmux-term; tmux kill-session -t check   # tmux-256color
   ```

## 2026-11-27 — Drop pyenv; `python` comes from uv

Done on: **pro**, **mini** (16 old project `.venv`s on pyenv's Pythons were left broken: unused; `uv sync` rebuilds one if needed).

Run the "uv package" entry below first.

### What changed in the repo

- **pyenv and pyenv-virtualenv are gone.** uv does everything they did: installing Pythons, reading
  `.python-version`, managing venvs. pyenv's global version was `system`, so `python` failed with
  "command not found" and `python3` was Apple's 3.9.
- `.zshrc` no longer runs `pyenv init`. `.zprofile` now puts `~/.local/bin` **first** on PATH (it used to
  be last), so uv's `python`/`python3` win over Homebrew's and Apple's. It also drops the dead
  `$HOMEBREW_PREFIX/opt/python/libexec/bin` entry.
- New `playground` alias activates `~/.venvs/playground`, a uv venv replacing the pyenv-virtualenv
  `playground`.
- ruff and pyright come from Homebrew only. With `~/.local/bin` first, uv-tool copies would shadow them.
- `brew uninstall pyenv` autoremoved `coreutils`, its dependency. `timeout` and the `g*` GNU tools
  come from it, so it's now installed explicitly and in the pro Brewfile. It also autoremoved
  `autoconf`, which only pyenv needed.

### Steps for each machine

1. **Remove uv-tool ruff/pyright** so Homebrew's copies win once `~/.local/bin` is first:

   ```sh
   for t in ruff pyright; do uv tool list | grep -q "^$t " && uv tool uninstall $t; done
   which ruff pyright   # both should be under /opt/homebrew/bin (after step 5's new shell)
   ```

2. **Make uv's Python the default `python`/`python3`**:

   ```sh
   uv python install 3.14 --default
   ls -l ~/.local/bin/python ~/.local/bin/python3
   ```

3. **Recreate the playground venv** (only if the pyenv one exists). Its packages are copied over:

   ```sh
   old=~/.pyenv/versions/playground
   if [ -x $old/bin/python ] && [ ! -d ~/.venvs/playground ]; then
     $old/bin/python -m pip list --format=freeze | grep -v '^pip=' > /tmp/playground-reqs.txt
     uv venv ~/.venvs/playground --python 3.14 && uv pip install --python ~/.venvs/playground -r /tmp/playground-reqs.txt
   fi
   ```

4. **Uninstall pyenv, keep coreutils.** `--force` removes every installed version of a formula.
   coreutils is installed first so autoremove can't take it:

   ```sh
   brew install coreutils
   brew list pyenv-virtualenv &>/dev/null && brew uninstall --force pyenv-virtualenv
   brew list pyenv &>/dev/null && brew uninstall --force pyenv
   brewsync doctor && brewsync dump   # drops pyenv from this machine's Brewfile and adds coreutils
   ```

5. **Open a new login shell and verify**, then trash `~/.pyenv`:

   ```sh
   exec zsh -l
   which python python3 ruff pyright; python --version   # python/python3 in ~/.local/bin, 3.14.x
   [ -d ~/.pyenv ] && mv ~/.pyenv ~/.Trash/pyenv-$(date +%Y%m%d)
   ```

## 2026-11-27 — uv package: uv-managed Pythons only

Done on: **pro**, **mini**.

### What changed in the repo

- **New `uv` stow package** with `~/.config/uv/uv.toml` setting `python-preference = "only-managed"`.
  uv tool venvs symlink to the interpreter they were built with. `cswap` was built on Homebrew's
  `python@3.15`. Homebrew then removed it, and the tool died with
  `bad interpreter: …/uv/tools/claude-swap/bin/python: no such file or directory`. From now on, uv only
  uses Pythons it downloaded itself (`~/.local/share/uv/python`), which Homebrew never touches.
- Existing tool venvs keep whatever interpreter they were built with, so each machine has to rebuild
  them once (step 3).

### Steps for each machine

1. **Upgrade uv.** Older uv releases only know about release-candidate builds of newer Pythons:

   ```sh
   brew upgrade uv; uv --version
   ```

2. **Stow the package.** If `~/.config/uv` already exists as a real folder, move it aside first:

   ```sh
   [ -d ~/.config/uv ] && [ ! -L ~/.config/uv ] && mv ~/.config/uv ~/.config/uv.bak
   cd ~/dotfiles && stow uv
   uv python find   # should print a path under ~/.local/share/uv/python
   ```

3. **Rebuild every uv tool on a uv-managed Python** (zsh). Each tool keeps its Python minor version;
   Apple's 3.9 moves to 3.14. Tools already on a managed Python are skipped. `uv tool upgrade` also
   updates each tool to its latest allowed version:

   ```zsh
   for t in ~/.local/share/uv/tools/*(/N); do
     name=${t:t}; target=$(readlink "$t/bin/python")
     [[ $target == $HOME/.local/share/uv/python/* ]] && { echo "$name: already managed"; continue; }
     ver=$(sed -n 's/^version_info = \([0-9]*\.[0-9]*\).*/\1/p' "$t/pyvenv.cfg")
     (( ${ver#3.} < 12 )) && ver=3.14
     uv tool upgrade --python "$ver" "$name"
   done
   for f in ~/.local/share/uv/tools/*/bin/python; do [ -e "$f" ] && echo "OK $f" || echo "BROKEN $f"; done
   ```

## 2026-11-09 — Remove oh-my-claudecode, own status line

Done on: **pro**, **mini**.

### What changed in the repo

- **oh-my-claudecode (OMC) is gone.** It ran about 25 Node hooks around every tool call, injected its own
  orchestration prompt, and mostly duplicated built-in features and other enabled plugins. Its
  marketplace pulled unpinned code from a single maintainer's repo, which then ran on every tool call.
- `claude/.claude/CLAUDE.md` now holds only the git conventions; the OMC prompt is gone.
- `claude/.claude/.omc-config.json` and `hud/omc-hud.mjs` are deleted. The status line is now
  `hud/statusline.mjs`, a single dependency-free script with the same layout: git branch and status, then
  model, effort, 5h/weekly usage, session time, context bar and tool/agent counts. It takes usage from
  Claude Code's status line input, so it reads no Keychain token and makes no network calls.
- `.omc/` is no longer in `.gitignore` or `.stow-global-ignore`, and the `lccbase` alias (Claude
  without OMC) is gone from `.zshrc`.

### Steps for each machine

1. **Uninstall the plugin and its marketplace** (each command is a no-op if already gone):

   ```sh
   claude plugin uninstall oh-my-claudecode@omc 2>/dev/null
   claude plugin marketplace remove omc 2>/dev/null
   claude plugin list 2>&1 | grep -i oh-my || echo "OMC plugin gone"
   ```

2. **Remove the dangling config symlink** left after `git pull`:

   ```sh
   [ -L ~/.claude/.omc-config.json ] && [ ! -e ~/.claude/.omc-config.json ] && rm ~/.claude/.omc-config.json
   ls ~/.claude/hud/statusline.mjs            # should exist (hud/ is a folded symlink)
   ```

3. **Archive OMC plans/specs/research, then delete all OMC state.** OMC wrote untracked `.omc/` folders
   into every project it ran in; this keeps any `*.md` and `research/` under `~/omc-archive/` first:

   ```sh
   A=~/omc-archive; mkdir -p "$A"
   find ~ -maxdepth 5 -type d -name .omc -not -path '*/Library/*' -not -path '*/node_modules/*' 2>/dev/null |
   while read -r d; do
     rel=${d#$HOME/}; rel=${rel%/.omc}
     (cd "$d" && find . -type f -name '*.md' -not -path '*/state/*' -not -path './sessions/*' -exec sh -c \
       'mkdir -p "$0/$(dirname "$1")" && cp -p "$1" "$0/$1"' "$A/$rel" {} \;)
     [ -d "$d/research" ] && mkdir -p "$A/$rel" && rsync -a --exclude .omc "$d/research" "$A/$rel/"
     rm -rf "$d"
   done
   rm -rf ~/.claude/plugins/cache/omc ~/.claude/plugins/oh-my-claudecode ~/.claude/plugins/data/oh-my-claudecode-omc
   find "$A" -type d -empty -delete 2>/dev/null
   find ~ -maxdepth 5 -type d -name .omc -not -path '*/Library/*' 2>/dev/null | wc -l   # should be 0
   ```

4. **Check the status line** in a new Claude Code session: two lines, no `[OMC#…]` label.

## 2026-10-17 — History rewrite, claude package holds only settings, leak guard

Done on: **pro**. **mini** (`leak-patterns` and `automode.local.json` come from the private repo, see the 2026-12-24 entry; steps 1–2 not needed, its last commit predated the rewrite so the pull fast-forwarded).

### What changed in the repo

- **History was rewritten** (`git filter-repo`) to remove work details from `claude/.claude/settings.json`
  and Anthropic's licensed skills from `claude/.claude/skills/synced/`. Every commit since 2026-09-21 has
  a new SHA, so **`git pull` will fail or merge old history back in**. Use the reset in step 2.
- The `claude` package now holds only hand-written files: `settings.json`, `CLAUDE.md`,
  `.omc-config.json`, `package-manager.json`, `hud/`. `skills/` and the unused `statusline.sh` are gone,
  and `claude/.claude/skills/` is gitignored.
- `~/.claude/skills` must be a real folder, not a symlink into the repo: Claude Code syncs account
  skills into it, and that churn was being committed.
- The Cloudflare skills now come from `cloudflare@claude-plugins-official`, enabled in `settings.json`,
  instead of copies in the repo.
- Work-specific `autoMode` entries moved to the untracked `~/.claude/automode.local.json`, loaded by
  `alias claude='claude --settings ~/.claude/automode.local.json'` in `~/.zshrc.local`. Claude Code
  reads `autoMode` only from user settings, managed settings or `--settings`, not from project settings.
- `.githooks/pre-commit` refuses generated paths, credential-like strings and the regexes in the
  untracked `~/.config/dotfiles/leak-patterns`.

### Steps for each machine

1. **Save local work.** `git -C ~/dotfiles status --short`; commit nothing yet. Stash it if anything shows:

   ```sh
   git -C ~/dotfiles stash push -u -m before-rewrite
   ```

2. **Reset to the rewritten history** (not `git pull`):

   ```sh
   git -C ~/dotfiles fetch origin
   git -C ~/dotfiles reset --hard origin/main
   git -C ~/dotfiles stash list | grep -q before-rewrite && git -C ~/dotfiles stash pop
   git -C ~/dotfiles status -sb                      # should show "## main...origin/main" with no ahead/behind
   ```

   If the stash pop conflicts on files under `claude/.claude/skills/`, drop those changes:
   `git -C ~/dotfiles checkout -- . && git -C ~/dotfiles stash drop`.

3. **Make `~/.claude/skills` a real folder** (close other Claude sessions first):

   ```sh
   [ -L ~/.claude/skills ] && rm ~/.claude/skills; mkdir -p ~/.claude/skills
   [ -L ~/.claude/statusline.sh ] && rm ~/.claude/statusline.sh
   ls -la ~/.claude/skills                          # real folder; start Claude and synced/ reappears
   ```

4. **Cloudflare plugin**: `claude plugin install cloudflare@claude-plugins-official` (skip if
   `claude plugin list | grep cloudflare` already shows it).

5. **Leak guard**:

   ```sh
   git -C ~/dotfiles config core.hooksPath .githooks
   mkdir -p ~/.config/dotfiles   # then copy ~/.config/dotfiles/leak-patterns from pro
   ```

6. **Work machines only**: copy `~/.claude/automode.local.json` from pro and add the alias above to
   `~/.zshrc.local`. Check with `zsh -ic 'alias claude'`.
7. Run `dotstow -nv`: it should report no conflicts. Then mark the machine as done under "Done on" above.

## 2026-10-01 — Global gitignore, dotstow, ~/.zshrc.local, new-machine checklist

Done on: **pro**, **mini**.

### What changed in the repo

- `git` package now includes `.config/git/ignore` (the global gitignore git reads by default).
- `.zshrc` defines `dotstow`: stows every package except `ssh` (reference only) and the other
  machines' `_brew_*`. Use it instead of `stow */`, which would link `ssh` and fight over `~/Brewfile`.
  Flags pass through: `dotstow -nv` (dry run), `dotstow -R` (restow).
- `.zshrc` sources `~/.zshrc.local` last if it exists (untracked; machine-only settings and secrets),
  like `.gitconfig` already includes `~/.gitconfig-local`. Both names are in `.gitignore`.
- README has a step-by-step "New Machine Setup".

### Steps for each machine

1. **Global gitignore**: if `~/.config/git/ignore` is a real file (not a symlink), merge any lines the
   repo copy lacks into `git/.config/git/ignore`, then replace it with the link:

   ```sh
   ls -l ~/.config/git/ignore
   diff ~/.config/git/ignore git/.config/git/ignore
   mv ~/.config/git/ignore ~/.config/git/ignore.bak && stow git
   git check-ignore -v --no-index x/.claude/settings.local.json   # should name ~/.config/git/ignore
   ```

2. **dotstow**: open a new shell, then `dotstow -nv`. It should only report `starship3.toml` (unused)
   or nothing; anything else is a package that isn't fully stowed on this machine. Run `dotstow` to
   link it, after moving aside any file it reports as a conflict.
3. Mark the machine as done under "Done on" above.

## 2026-10-01 — Shell color scripts copied into the dotfiles

Done on: **pro**, **mini**.

### What changed in the repo

- New `colorscripts` package: the 11 scripts `.zshrc` used, copied unmodified from
  https://gitlab.com/dwt1/shell-color-scripts (commit `576735c`; upstream unchanged since 2023), with its
  MIT `LICENSE` and a `CREDITS.md` for the creator (Derek Taylor) and each script's author.
  Stows to `~/.local/share/colorscripts/`.
- `.zshrc` runs a random executable script from there directly with `bash` (~3 ms) instead of
  `colorscript exec <index>` (~90 ms). The old numeric indexes depended on `find` order, so other
  machines could show different scripts than intended.
- The old `sudo make install` copy (`/opt/shell-color-scripts`, `/usr/local/bin/colorscript`) is no
  longer used.

### Steps for each machine

1. `stow colorscripts`, then open a new terminal: a color script should print as before.
2. Remove the old install, if present. The user runs this in their own terminal (`sudo` needs a
   password, which an agent can't type):

   ```sh
   ls -d /opt/shell-color-scripts /usr/local/bin/colorscript ~/shell-color-scripts 2>/dev/null
   sudo rm -rf /opt/shell-color-scripts /usr/local/bin/colorscript
   rm -rf ~/shell-color-scripts      # clone; check `git -C ~/shell-color-scripts status` first
   ```

3. Mark the machine as done under "Done on" above.

## 2026-10-01 — zsh cleanup and speed-ups

Done on: **pro**, **mini**.

### What changed in the repo

- `brewdump` now runs `brewsync dump` (the old `brew bundle dump --describe` fails on Homebrew 7).
- `ccat` uses `bat` (`pygmentize` isn't installed).
- `$MACHINE` detection lowercases `LocalHostName` before matching. The Mini is `Andrews-Mac-mini`;
  the shared brewsync config was corrected to that spelling (it said `Andrews-Mac-Mini`).
- Startup ~0.65 s → ~0.25 s (before `colorscript`): `$HOMEBREW_PREFIX` instead of `brew --prefix`,
  cached `compinit` (rebuilt daily; after installing new completions run `rm ~/.zcompdump && rezsh`),
  `thefuck --alias` once with `alias fk=fuck`, and nvm loaded on first `nvm` call. The default Node
  (`~/.nvm/alias/default`) is still put on PATH at startup, so `node`/`npm` work as before.
- History: `SHARE_HISTORY`, `HIST_IGNORE_ALL_DUPS`, `HIST_IGNORE_SPACE`, `HIST_REDUCE_BLANKS`, 50k entries.
- Removed: Poetry env var, `~/.zfunc` fpath, PATH lines duplicated from `.zprofile`, commented-out leftovers.
  The Android SDK block only runs if `~/Library/Android/sdk` exists.

### Steps for each other machine

1. Open a new shell after pulling, then check: `echo $MACHINE` (must be this machine), `node -v`,
   `nvm --version`, `brewdump --help` (shows brewsync dump help).
2. If `$MACHINE` is `unknown`, compare `scutil --get LocalHostName` with the `case` in `zsh/.zshrc`.
3. Mark the machine as done under "Done on" above.

## 2026-10-01 — Stow k9s, nap and a shared brewsync config

Done on: **pro**, **mini**.

### What changed in the repo

- **New `brewsync` package**: `brewsync/.config/brewsync/config.yaml` and `ignore.yaml`, shared by all
  machines. `current_machine` is now `auto`: each machine finds itself by matching
  `scutil --get LocalHostName` against `machines.<name>.hostname`. `history.log` stays local (not in the package).
  brewsync saves both files in place (`os.WriteFile`), so the symlinks survive brewsync's own edits.
- **k9s and nap** were already in the repo but weren't stowed on pro, so both ran on defaults. They are
  stowed there now. k9s may rewrite `config.yaml` when it saves settings, which changes the repo file;
  review `git diff k9s/` before committing.

### Steps for each other machine

Run in `~/dotfiles` after pulling.

1. **brewsync**: keep this machine's ignore entries before replacing the files.

   ```sh
   diff ~/.config/brewsync/ignore.yaml brewsync/.config/brewsync/ignore.yaml
   ```

   If this machine has entries the repo copy lacks, add them to `brewsync/.config/brewsync/ignore.yaml`.
   Then move the local files aside and stow:

   ```sh
   mkdir -p ~/brewsync-config-backup
   mv ~/.config/brewsync/config.yaml ~/.config/brewsync/ignore.yaml ~/brewsync-config-backup/
   stow brewsync
   scutil --get LocalHostName        # must match this machine's hostname in config.yaml (case is ignored
                                     # with brewsync v0.1.5+; exact match before that)
   brewsync doctor                   # "Current machine" must show this machine
   ```

   If the hostname doesn't match, fix it in `brewsync/.config/brewsync/config.yaml` and commit.
   Never run `brewsync dump` while `doctor` shows the wrong machine.

2. **k9s**: if `~/.config/k9s/config.yaml` or `aliases.yaml` are real files (not symlinks), move them
   aside, then stow:

   ```sh
   ls -l ~/.config/k9s/
   mkdir -p ~/k9s-config-backup && mv ~/.config/k9s/config.yaml ~/.config/k9s/aliases.yaml ~/k9s-config-backup/ 2>/dev/null
   stow k9s
   ```

3. **nap**: `stow nap` (needed for `NAP_CONFIG=~/.config/nap/config.yaml` from `.zshrc` to exist).

4. Check that nothing else is half-stowed: `for p in */; do stow -nv "${p%/}" 2>&1 | grep -q "^LINK\|conflict" && echo "${p%/}"; done`
   should print nothing except `ssh` (reference only, never stow), the other machines' `_brew_*` packages,
   and `starship` (its unused `starship3.toml` isn't linked; only `starship.toml` is read).

5. Mark the machine as done under "Done on" above.

## 2026-10-01 — Remove Kulala, Cursor, Antigravity, Warp, neofetch; fix AeroSpace cask name

Done on: **pro** (all steps), **mini** (all steps). **air**: tap trust only.

### What changed in the repo

- **nvim**: removed `kulala.nvim` (`lua/plugins/kulala.lua`, `lazy-lock.json` entry). Its own spec loads on
  `VimLeavePre`, and since 2026-09-30 it asks for a "kulala-core" license token via a hidden
  `inputsecret()` prompt, so `:qa` / `q` froze the terminal on quit.
- **Removed stow packages**: `cursor/`, `antigravity/`, `warp/`, `neofetch/`, `rectangle/`, `poetry/`.
- **Removed `master_code/`**: VS Code is the only editor left, so `settings.json` and `keybindings.json`
  are now plain files in `vscode/Library/Application Support/Code/User/` (were symlinks into
  `master_code/`). Dropped the Cursor-only `cursor.cpp.disabledLanguages` setting.
- **Removed `_scripts/`**: the extension scripts read `*-extensions.txt` files that were deleted in
  `bf5812f` (Dec 2025) when brewsync took over; `setup-ide-settings.sh` only maintained the
  `master_code` symlinks. VS Code extensions are tracked as `vscode "..."` lines in the Brewfiles.
- **`_brew_pro/Brewfile`**: removed `neofetch`; AeroSpace is `cask "nikitabobko/tap/aerospace"`.
- **Docs**: `CLAUDE.md`, `AGENTS.md`, `README.md` updated. `ssh/` is a reference copy only — never stow
  it (so don't use `stow */`, which would link it).

### Why AeroSpace showed up as `cask "aerospace"`

Homebrew 7 added tap trust. For a cask from an untrusted tap, `brew bundle dump` (used by
`brewsync dump`) can't read the tap's cask file and falls back to the installed copy, which has no
tap name or description, so it writes the short `cask "aerospace"`. Trusting the tap fixes it.

### Steps for each other machine

Run in `~/dotfiles`. Skip a step if it's already done.

1. **Remove symlinks left pointing at deleted packages.** If you haven't pulled yet, run
   `stow -D cursor antigravity warp neofetch` *before* `git pull`. If you already pulled, the
   package folders are gone, so delete the broken links directly:

   ```sh
   find ~ -maxdepth 6 -type l ! -exec test -e {} \; -print 2>/dev/null \
     | grep -E "dotfiles/(cursor|antigravity|warp|neofetch)/"     # review the list
   find ~ -maxdepth 6 -type l ! -exec test -e {} \; -print 2>/dev/null \
     | grep -E "dotfiles/(cursor|antigravity|warp|neofetch)/" | while read -r l; do rm "$l"; done
   rmdir ~/.config/neofetch 2>/dev/null
   ```

   Then confirm VS Code still resolves its settings:
   `head -3 ~/Library/Application\ Support/Code/User/settings.json`

2. **nvim**: open nvim and run `:Lazy clean` (removes the kulala plugin), then optionally
   `rm -rf ~/.local/state/nvim/kulala.nvim ~/.local/share/nvim/kulala.nvim`.
   Check quitting is instant: `nvim --headless +qa` should return immediately.

3. **Homebrew tap trust** (fixes short cask names in dumps):

   ```sh
   brew trust --json=v1                       # list trusted taps
   brew trust --tap nikitabobko/tap           # if missing (already done on air)
   brew trust --tap jesseduffield/lazygit     # optional: pro trusts it; nothing installs from it
   brew bundle dump --file=- | grep -B1 aerospace   # expect the description + nikitabobko/tap/aerospace
   ```

   If it still prints `cask "aerospace"`, run `brew reinstall --cask nikitabobko/tap/aerospace`.

4. **neofetch** (fastfetch replaces it): `brew uninstall neofetch`.

5. **brewsync config**: now shared through the `brewsync` stow package (already without `cursor`
   and `antigravity`). Do the "Stow k9s, nap and a shared brewsync config" entry above before step 7.

6. **brewsync binary**: update to v0.1.5 (pushed to brewsync `main`: case-insensitive hostname match,
   tap-qualified names and descriptions in the `brew list` fallback, `trusted: true` kept in dumps):
   `cd ~/code/brewsync && git pull && make install && brewsync --version` (expect `v0.1.5`).

7. **Regenerate this machine's Brewfile**: `brewsync dump`, then review `git diff _brew_<machine>/Brewfile`
   (expect neofetch removed and the full AeroSpace name) and commit.

8. Mark the machine as done under "Done on" above.
