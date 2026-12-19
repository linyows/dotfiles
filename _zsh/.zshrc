# .zshrc — oh-my-zsh を使わない軽量版

# tmux {{{
if [[ -z $TMUX ]]; then
  tmux new-session
  exit
fi
# }}}

# Vars {{{
export LANG=ja_JP.UTF-8
export LC_CTYPE=ja_JP.UTF-8
export TERM=xterm-256color
export EDITOR=vim
export BLOCKSIZE=1024
export LS_COLORS='no=00:di=00;38;05;44:ln=01;35:pi=33:so=01;32:bd=00;38;05;44:cd=00;38;05;44:ex=01;32:*.c=36:*.cc=36:*.h=33:*.cmd=01;32:*.exe=01;32:*.com=01;32:*.btm=01;32:*.bat=01;32:*.app=01;32:*.tar=00;31:*.tgz=00;31:*.arj=00;31:*.taz=00;31:*.lzh=00;31:*.zip=00;31:*.z=00;31:*.Z=00;31:*.gz=00;31:*.sit=00;31:*.sitX=00;31:*.zip=00;31:*.bin=00;31:*.hqx=00;31:*.jpg=00;35:*.jpeg=00;35:*.gif=00;35:*.bmp=00;35:*.xbm=00;35:*.xpm=00;35:*.tif=00;35:*.tiff=00;35:*.pdf=00;35:*.avi=00;35:*.mov=00;35:*.mpg=00;35:*.mpeg=00;35:*.asf=00;35:*.wmv=00;35:*.rm=00;35:*.swf=00;35:*.mp3=00;35:*.aiff=00;35:*.aif=00;35:*.snd=00;35:*.wav=00;35:'
export ZLS_COLORS=$LS_COLORS

REPORTTIME=3                  # 3秒以上かかったコマンドは統計を表示
WORDCHARS=${WORDCHARS:s,/,,}  # / も単語区切りにする

# 既存の履歴ファイルをそのまま使う
HISTFILE=$HOME/.zsh-history
HISTSIZE=100000
SAVEHIST=100000
# }}}

# PATH (ツール類) {{{
path=(
  $HOME/.docker/bin(N-/)
  $HOME/.local/bin(N-/)
  $HOME/.antigravity/antigravity/bin(N-/)
  $HOME/.bun/bin(N-/)
  $HOME/.tiup/bin(N-/)
  $HOME/.pyenv/bin(N-/)
  $path
)
export BUN_INSTALL=$HOME/.bun
export PYENV_ROOT=$HOME/.pyenv
# }}}

# Options {{{
# 履歴
setopt APPEND_HISTORY INC_APPEND_HISTORY SHARE_HISTORY EXTENDED_HISTORY
setopt HIST_IGNORE_DUPS HIST_EXPIRE_DUPS_FIRST HIST_SAVE_NO_DUPS HIST_REDUCE_BLANKS HIST_NO_STORE HIST_EXPAND
# ディレクトリ
setopt AUTO_CD AUTO_PUSHD PUSHD_IGNORE_DUPS
# 補完
setopt AUTO_LIST AUTO_MENU AUTO_PARAM_SLASH AUTO_PARAM_KEYS LIST_TYPES LIST_PACKED
setopt COMPLETE_IN_WORD GLOB_COMPLETE
# glob
setopt EXTENDED_GLOB GLOB_DOTS MARK_DIRS NUMERIC_GLOB_SORT BRACE_CCL
# その他
setopt AUTO_RESUME CHECK_JOBS CORRECT CORRECT_ALL HASH_CMDS PROMPT_SUBST TRANSIENT_RPROMPT
setopt RM_STAR_WAIT NO_BEEP NO_LIST_BEEP NO_FLOW_CONTROL INTERACTIVE_COMMENTS
# }}}

# Completion {{{
typeset -U fpath
fpath=(
  $HOME/.zsh/func(N-/)
  $HOME/.dotfiles/bin/zload(N-/)
  /opt/homebrew/share/zsh/site-functions(N-/)
  $fpath
)

# compinit は1回だけ。ダンプが24時間以内なら再生成・権限チェックを省略
autoload -Uz compinit
if [[ -n $HOME/.zcompdump(#qN.mh+24) ]]; then
  compinit -u
else
  compinit -C
fi

zstyle ':completion:*:default' menu select=1
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'
zstyle ':completion:*:cd:*' tag-order local-directories path-directories
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*' format '%B%d%b'
zstyle ':completion:*' group-name ''
zstyle ':completion:*' use-cache true
zstyle ':completion:*' cache-path $HOME/.zcompcache
zstyle ':completion:*' verbose yes

[[ -s $HOME/.bun/_bun ]] && source $HOME/.bun/_bun
autoload -Uz zload
# }}}

# Key bindings {{{
bindkey -e

# 入力済みの文字列で前方一致の履歴検索 (^P/^N, ↑/↓)
autoload -Uz history-search-end
zle -N history-beginning-search-backward-end history-search-end
zle -N history-beginning-search-forward-end history-search-end
bindkey '^p'   history-beginning-search-backward-end
bindkey '^n'   history-beginning-search-forward-end
bindkey '\ep'  history-beginning-search-backward-end
bindkey '\en'  history-beginning-search-forward-end
bindkey '^[[A' history-beginning-search-backward-end
bindkey '^[[B' history-beginning-search-forward-end
bindkey '^[OA' history-beginning-search-backward-end
bindkey '^[OB' history-beginning-search-forward-end

bindkey '^R' history-incremental-pattern-search-backward
bindkey '^S' history-incremental-pattern-search-forward

# Home / End / Delete
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[[3~' delete-char
# }}}

# Peco {{{
if (( $+commands[peco] )); then
  for f ($HOME/.zsh/peco-sources/*.zsh(N)) source $f
  bindkey '^r' peco-select-history
  bindkey '^g' peco-git-recent-branches
  bindkey '^o' peco-git-hashes
  bindkey '^p' peco-functions
  bindkey '^z' peco-z
  bindkey '^x' peco-cd
  bindkey '^t' peco-rake-tasks
  bindkey '^s' peco-src
  bindkey '^k' peco-snippets
  bindkey '^b' peco-bd
  bindkey '^v' peco-open-by-vim
fi
# }}}

# z (cd 履歴。precmd へのフックは z.sh 自身が登録する) {{{
[[ -f $HOME/.zsh/plugin/z/z.sh ]] && source $HOME/.zsh/plugin/z/z.sh
# }}}

# ディレクトリが変わったらディレクトリスタックを表示
chpwd_functions+=(dirs)

# Prompt {{{
# linyows テーマ相当 (oh-my-zsh 非依存)
_prompt_git() {
  local ref
  ref=$(git symbolic-ref --short HEAD 2>/dev/null) || { print -n '🌴 '; return }
  if [[ -n $(git status --porcelain --untracked-files=no 2>/dev/null | head -1) ]]; then
    print -n "%F{243}${ref}%f 🏀 "
  else
    print -n "%F{243}${ref}%f 🏄 "
  fi
}
PROMPT='%F{32}%c%f $(_prompt_git)'
RPROMPT='%F{243}%n@%m %F{32}$PWD%f'
# }}}

# Aliases / functions {{{
[[ -f $HOME/.zsh/func/misc.zsh ]] && source $HOME/.zsh/func/misc.zsh
[[ -f $HOME/.zsh_aliases ]] && source $HOME/.zsh_aliases

# Remote Control 中に Mac がアイドルスリープしないよう、claude の実行中は caffeinate する
(( $+commands[caffeinate] )) && alias claude='caffeinate -i claude'
# }}}

# Plugins (brew install zsh-autosuggestions zsh-syntax-highlighting) {{{
# syntax-highlighting は最後に読み込む必要がある
() {
  local share=/opt/homebrew/share
  [[ -f $share/zsh-autosuggestions/zsh-autosuggestions.zsh ]] &&
    source $share/zsh-autosuggestions/zsh-autosuggestions.zsh
  [[ -f $share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] &&
    source $share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
}
# }}}

[[ -f $HOME/.zshrc.local ]] && source $HOME/.zshrc.local
