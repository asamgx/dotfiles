
eval "$(/opt/homebrew/bin/brew shellenv)"

# ~/.local/bin goes first: it holds uv's default `python`/`python3` (`uv python install --default`)
# and uv tool executables, which must win over Homebrew's and Apple's /usr/bin/python3.
export PATH="$HOME/.local/bin:$PATH"

# Added by OrbStack: command-line tools and integration
# This won't be added again if you remove it.
source ~/.orbstack/shell/init.zsh 2>/dev/null || :

# mini: SSH sessions can't open the login keychain, so git can't unlock the GitHub key. Use the desktop
# session's SSH agent instead. Here, not in .zshrc, so `ssh mini 'zsh -lc "git pull"'` gets it too.
# Needs a login at the desktop (a locked screen is fine) with the key used once since boot.
if [[ -z $SSH_AUTH_SOCK && "$(scutil --get LocalHostName 2>/dev/null)" == Andrews-Mac-mini ]]; then
  _s=(/private/tmp/com.apple.launchd.*/Listeners(N=U))
  (( $#_s )) && export SSH_AUTH_SOCK=$_s[1]
  unset _s
fi
