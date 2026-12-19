# .zshenv — 全ての zsh (スクリプト含む) で読まれるので、外部コマンドを呼ばず最小限に保つ

# PATH: 先頭ほど優先。(N-/) で存在しないディレクトリは自動で除外される
typeset -U path cpath
path=(
  $HOME/bin(N-/)
  $HOME/.dotfiles/bin(N-/)
  $HOME/git/config/bin/*(N-/)
  $HOME/sbin(N-/)
  $HOME/node_modules/.bin(N-/)
  $HOME/.rbenv/bin(N-/)
  $HOME/.rbenv/shims(N-/)
  $HOME/.nodebrew/current/bin(N-/)
  /usr/local/bin(N-/)
  /usr/local/sbin(N-/)
  /opt/homebrew/bin(N-/)
  /opt/homebrew/sbin(N-/)
  /usr/bin /bin /usr/sbin /sbin
  $HOME/.cargo/bin(N-/)
)

cpath=(/usr/local/include(N-/) /opt/homebrew/include(N-/))
export CPATH=${(j/:/)cpath}

# Go
if [[ -d $HOME/.go ]]; then
  export GOPATH=$HOME/.go
  path+=($GOPATH/bin)
fi

[[ -f $HOME/.zshenv.local ]] && source $HOME/.zshenv.local
