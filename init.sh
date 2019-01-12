#!/bin/bash
# 
# .xinitrc
#
# Executed by startx

# Lower delay until first repeat and increase repetition frequency
xset r rate 300 30 &

source $HOME/.zshrc &

# Keyboard setup
# English(US)   default
# Swedish       secondary
# Toggle: alt+shift
# Caps -> Super (Windows key)
setxkbmap -model pc105 \
        -layout us,se \
        -variant ,nodeadkeys \
        -option grp:alt_shift_toggle \
        caps:super &

workscreens &

# Load ssh agent and add id_rsa
#eval "$(ssh-agent -s)" 2>&1 >/dev/null &
#ssh-add ~/.ssh/id_rsa 2>&1 >/dev/null &
xss-lock -- i3lock -n &

#!/bin/bash
#
# Initialization script for vim and bash
#

echo 

# For prettier echo
red='\033[0;91m'
green='\033[0;92m'
yellow='\033[0;93m'
blue='\033[0;94m'
purple='\033[0;95m'
cyan='\033[0;96m'
white='\033[0;97m'
color_off='\033[0m'

pprint() {
  echo -e "[${purple}Dotfiles setup${color_off}]: ${green}${1}${color_off}"
}

# Bash config
if [ -f "$HOME/.bashrc" ]; then
  pprint "Found a .bashrc file, moving to .bashrc.bak"
  mv $HOME/.bashrc $HOME/.bashrc.bak
fi

pprint "Creating .bashrc file"

cat > $HOME/.bashrc << 'EOL'
# ~/.bashrc: executed by bash(1) for non-login shells.
# see /usr/share/doc/bash/examples/startup-files (in the package bash-doc)
# for examples

# Path setup
export PATH="$HOME/miniconda3/bin:$PATH"
export PATH="$PATH:$HOME/bin"

# Load aliases
if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi

# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

# don't put duplicate lines or lines starting with space in the history.
# See bash(1) for more options
HISTCONTROL=ignoreboth

# append to the history file, don't overwrite it
shopt -s histappend

# ignore case when using cd
bind 'set-completion-ignore-case on'

# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
HISTSIZE=1000
HISTFILESIZE=2000

# check the window size after each command and, if necessary,
# update the values of LINES and COLUMNS.
shopt -s checkwinsize

# If set, the pattern "**" used in a pathname expansion context will
# match all files and zero or more directories and subdirectories.
shopt -s globstar

# make less more friendly for non-text input files, see lesspipe(1)
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# uncomment for a colored prompt, if the terminal has the capability; turned
# off by default to not distract the user: the focus in a terminal window
# should be on the output of commands, not on the prompt
# force_color_prompt=yes

if [ -n "$force_color_prompt" ]; then
    if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
      # We have color support; assume it's compliant with Ecma-48
      # (ISO/IEC-6429). (Lack of such support is extremely rare, and such
      # a case would tend to support setf rather than setaf.)
      color_prompt=yes
    else
      color_prompt=
    fi
fi

color_red="\033[0;31m"
color_yellow="\033[0;33m"
color_green="\033[0;32m"
color_ochre="\033[38;5;95m"
color_blue="\033[0;34m"
color_white="\033[0;37m"
color_reset="\033[0m"

# git_color() {
#   local git_status="$(git status 2> /dev/null)"

#   if [[ ! $git_status =~ "working directory clean" ]]; then
#     echo -e $color_red
#   elif [[ $git_status =~ "Your branch is ahead of" ]]; then
#     echo -e $color_yelloW
#   elif [[ $git_status =~ "nothing to commit" ]]; then
#     echo -e $color_green
#   else
#     echo -e $color_ochre
#   fi
# }

git_info() {
  local git_status="$(git status 2> /dev/null)"
  local on_branch="On branch ([^${IFS}]*)"
  local on_commit="HEAD detached at ([^${IFS}]*)"

  local untracked_files="Untracked files:"
  local not_staged="Changes not staged for commit:"
  local staged="Changes to be committed:"
  local branch_is_ahead="Your branch is ahead of"

  if git status &>/dev/null; then
    local msg="("

    if [[ $git_status =~ $on_branch ]]; then
      local branch=${BASH_REMATCH[1]}
      msg+="${color_blue}${branch}${color_reset}"
    elif [[ $git_status =~ $on_commit ]]; then
      local commit=${BASH_REMATCH[1]}
      msg+="${color_blue}${commit}${color_reset}"
    fi

    if [[ $git_status =~ $branch_is_ahead ]]; then
      msg+="|${color_green}\u2191${color_reset}"
    fi

    msg+=")"

    if [[ $git_status =~ $untracked_files
      || $git_status =~ $not_staged 
      || $git_status =~ $staged ]]; then
    
      msg+=" "

      if [[ $git_status =~ $untracked_files ]]; then
        msg+="${color_red}\u271A${color_reset}"
      fi

      if [[ $git_status =~ $not_staged ]]; then
        msg+="${color_yellow}\u271A${color_reset}"
      fi

      if [[ $git_status =~ $staged ]]; then
        msg+=" ${color_green}\u25CF${color_reset}"
      fi

      msg+=" "
    fi
    echo -e "$msg"
  fi
}

# user 
PS1="\[${color_red}\]\u\[${color_reset}\]"
# @ host
PS1+=" @ \[${color_yellow}\]\h\[${color_reset}\]"
# Current working directory
PS1+=" in \[${color_green}\]\w\[${color_reset}\]"
# (git_branch)
PS1+=" \$(git_info)"
# newline + '#' for root otherwise $
PS1+="\n\$ "
export PS1



# enable color support of ls and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
fi

# enable programmable completion features (you don't need to enable
# this, if it's already enabled in /etc/bash.bashrc and /etc/profile
# sources /etc/bash.bashrc).
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi

if [ -z "$SSH_AUTH_SOCK" ] ; then
  eval `ssh-agent -s`
  ssh-add
fi
EOL


if [ -f "$HOME/.bash_aliases" ]; then
  pprint "Found a .bash_aliases file, moving to .bash_aliases.bak"
  mv $HOME/.bash_aliases $HOME/.bash_aliases.bak
fi

pprint "Creating .bash_alias file..."
cat > $HOME/.bash_aliases << 'EOL'
alias ls='ls --color=auto'

alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'

alias dir='dir --color=auto'
alias vdir='vdir --color=auto'

alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'

# Add an "alert" alias for long running commands.  Use like so:
#   sleep 10; alert
alias alert='notify-send --urgency=low -i "$([ $? = 0 ] && echo terminal || echo error)" "$(history|tail -n1|sed -e '\''s/^\s*[0-9]\+\s*//;s/[;&|]\s*alert$//'\'')"'

alias dc="docker-compose"
alias dcf="docker-compose -f docker-compose.yml"
alias mk="minikube"
alias k="kubectl"
alias tf="terraform"
alias expargs='export $(cat .env | xargs)'

# https://hackernoon.com/handy-docker-aliases-4bd85089a3b8
alias dm='docker-machine'
alias dmx='docker-machine ssh'
alias dk='docker'
alias dki='docker images'
alias dks='docker service'
alias dkrm='docker rm'
alias dkl='docker logs'
alias dklf='docker logs -f'
alias dkflush='docker rm `docker ps --no-trunc -aq`'
alias dkflush2='docker rmi $(docker images --filter "dangling=true" -q --no-trunc)'
alias dkt='docker stats --format "table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.NetIO}}"'
alias dkps="docker ps --format '{{.ID}} ~ {{.Names}} ~ {{.Status}} ~ {{.Image}}'"

cd() {
  builtin cd "$@" && ls -F
}
EOL

if [ -f "$HOME/.vimrc" ]; then
  pprint "Found a .vimrc file, moving to .vimrc.bak"
  mv $HOME/.vimrc $HOME/.vimrc.bak
fi

pprint "Creating .vimrc file..."
cat > ~/.vimrc << 'EOL'
set nocompatible
filetype plugin indent on

set encoding=utf-8
set fileencoding=utf-8
scriptencoding utf-8

set history=256 
set timeoutlen=250
set clipboard+=unnamed          " copy to clipboard
set pastetoggle=<F10>               " set pastemode (no formatting)
set shiftround                      " round indent to multiple of shiftwidth
set t_Co=256

set autowrite
set autoread

set nobackup
set nowritebackup
set directory=~/.tmp
set noswapfile

set hidden                          " enables swapping of files without saving

set hlsearch
set ignorecase
set smartcase
set incsearch

let mapleader = ' '
let maplocalleader = '	'

" ===================[Formatting]===================

set fo+=l " wrap lines wider than the window without linebreaking
set fo-=o " automatically insert the current comment leader after hitting 'o' or 'O' in Normal mode.
set fo-=r " do not automatically insert a comment leader after an enter
set fo-=t " do not auto-wrap text using textwidth (does not apply to comments)

set wrap
set linebreak
set textwidth=0
set wrapmargin=0

set tabstop=2
set softtabstop=2
set shiftwidth=2
set expandtab
set smarttab

set backspace=indent
set backspace+=eol
set backspace+=start
set autoindent
set cindent

" ===================[Visual]===================
syntax on
" set background=dark

let base16colorspace=256 " Access colors present in 256 colorspace

set mousehide

set number
set relativenumber
set showmatch
set matchtime=2

set incsearch
set nohlsearch

set wildmode=list:longest,full

set completeopt+=preview

set novisualbell
set noerrorbells

set laststatus=2
set shortmess=atI
set showcmd
set scrolloff=2

set foldenable
set foldmethod=syntax

set foldopen=block,hor,tag
set foldopen+=percent,mark
set foldopen+=quickfix
set foldlevelstart=99

set virtualedit=block

set splitbelow
set splitright

set iskeyword-=_

" set list
set listchars=tab:▸\ ,eol:¬ 

" Ctrl-j is normally bound to 0x00 or NULL, make it available for binding
let g:C_Ctrl_j = 'off'

" Enable javascript folding
let javaScript_fold=1

" Just in case I ever stop using Linux *sob*
if has("gui_running")
  set guioptions-=m guioptions-=T guioptions-=r guioptions-=L
  if has("x11")
    set guifont=-*-consolas-r-normal-*-*-60-*-*-m-*-*
  endif
endif


" =================================[ Movement ]=================================

" Press jk to exit insert mode
inoremap jk <esc>
vnoremap jk <esc>

nnoremap <C-l> :tabnext<cr>
nnoremap <C-h> :tabprevious<cr>

" <tab><tab> to change to the next buffer
nnoremap <localleader><tab> :bn<cr>

" <space><tab> to change to the next window
nnoremap <leader><tab> <c-w><c-w>

" Tab movement
nnoremap <leader>1 {1}gt
nnoremap <leader>2 {2}gt
nnoremap <leader>3 {3}gt
nnoremap <leader>4 {4}gt
nnoremap <leader>h gT
nnoremap <leader>l gt

" Move between paragraphs
nmap <C-k> {
nmap <C-j> }

" ==============================[ Text formatting ]==============================

" Quicker indent
nnoremap < my<<`y
nnoremap > my>>`y
vnoremap < <gv
vnoremap > >gv

" Fix indent of the document by pressing = twice
nnoremap == m`gg=G``zz

" Press <tab>j or <tab>k to insert a row below or above the current line 
" respectively. Works with modifiers ([count]<tab>j) e.g. 5<tab>j
" Note: Requires vim-unimpaired, otherwise use m`o<esc>`` and m`O<esc>``
nmap <leader>j ]<space>
nmap <leader>k [<space>

" Bubble a line up or down
" Note: Requires vim-unimpaired, otherwise use ddkP and ddp
nmap <localleader>k [e
nmap <localleader>j ]e

" ==================================[ Folding ]==================================

" Note: requires matchit to properly fold functions
nnoremap <leader>c zf%

" Open a fold using leader o
nnoremap <leader>o za

" ==============================[ Copy and paste ]==============================

" Paste from x buffer 
" Note: write :version to check compability (requires xterm_clipboard)
nnoremap <leader>p :set paste<cr>"+p :set nopaste<cr>
nnoremap <leader>P :set paste<cr>"+P :set nopaste<cr>

" Copy to x buffer using yy or ctrl+c (yy is originally analogous to Y)
" "<reg>y copies the selected text to register <reg>
vnoremap yy my"+y`y
vnoremap <C-c> "+y

" ================================[ Set options ]================================

nnoremap <silent><localleader>p :set paste!<cr>

" =============================[ Window management ]=============================

" Resize the vertically split windows
" Note: The resize is relative to the currently focused window
nnoremap <localleader>h :vert res +10<cr>
nnoremap <localleader>l :vert res -10<cr>
nnoremap <leader>+ :res +10<cr>
nnoremap <leader>- :res -10<cr>

" Split vertically using <leader>v and horizontally using <leader>s
nnoremap <leader>v :vsp<cr>
nnoremap <leader>s :sp<cr><c-w><c-w>

" ==================================[ Folding ]==================================

" Note: requires matchit to properly fold functions
nnoremap <leader>c zf%

" Open a fold using leader o
nnoremap <leader>o za

" ==============================[ Copy and paste ]==============================

" Paste from x buffer 
" Note: write :version to check compability (requires xterm_clipboard)
nnoremap <leader>p :set paste<cr>"+p :set nopaste<cr>
nnoremap <leader>P :set paste<cr>"+P :set nopaste<cr>

" Copy to x buffer using yy or ctrl+c (yy is originally analogous to Y)
" "<reg>y copies the selected text to register <reg>
vnoremap yy my"+y`y
vnoremap <C-c> "+y

" ===================================[ Misc ]===================================

" Nicer bindings for basic commands
nnoremap , :
nnoremap <leader>w :w!<cr>
nnoremap <leader>q :q!<cr>
" Close QuickFix window using leader qf
nnoremap <leader>qf :ccl<cr>

" Saves using Ctrl-S, but only if the buffer has been changed
noremap <C-s> :update<cr>
imap {<CR> {<CR>}<ESC>O
EOL