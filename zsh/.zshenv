# Keep PATH entries unique. Nested login shells (tmux panes) re-run .zprofile/.zshrc, which would
# otherwise prepend the same dirs again; zsh keeps the first occurrence, so the order stays right.
typeset -U path PATH

. "$HOME/.cargo/env"
