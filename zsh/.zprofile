
eval "$(/opt/homebrew/bin/brew shellenv)"

# ~/.local/bin goes first: it holds uv's default `python`/`python3` (`uv python install --default`)
# and uv tool executables, which must win over Homebrew's and Apple's /usr/bin/python3.
export PATH="$HOME/.local/bin:$PATH"

# Added by OrbStack: command-line tools and integration
# This won't be added again if you remove it.
source ~/.orbstack/shell/init.zsh 2>/dev/null || :
