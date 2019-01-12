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

    msg+=") "

    if [[ $git_status =~ $untracked_files
      || $git_status =~ $not_staged 
      || $git_status =~ $staged ]]; then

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