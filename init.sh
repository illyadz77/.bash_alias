#!/bin/bash
#
# Initialization script for vim, git, bash and tmux
# 
# Example usage:
#
# ./init.sh bash vim
#

# Exit on fail
set -e

# Links to configuration files
gist_url='https://gist.githubusercontent.com/sebnyberg/92587e2423feabc02156e600781e90ac'

vimrc_url="${gist_url}/raw/.vimrc"
bashrc_url="${gist_url}/raw/.bashrc"
bash_aliases_url="${gist_url}/raw/.bash_aliases"
tmux_config_url="${gist_url}/raw/.tmux.conf"

# Parse arguments
while [[ $# -gt 0 ]];
do
  opt="$1"
  shift;
  case "$opt" in
    "bash") init_bash=true ;;
    "vim") init_vim=true ;;
    "tmux") init_tmux=true ;;
    *) echo >&2 "Invalid option: $@, choose one of: tmux, bash, vim"; exit 1;;
  esac
done

# Terminal echo colors
color_red='\033[0;91m'
color_green='\033[0;92m'
color_yellow='\033[0;93m'
color_blue='\033[0;94m'
color_purple='\033[0;95m'
color_cyan='\033[0;96m'
color_white='\033[0;97m'
color_off='\033[0m'

# Generate collision-safe path for putting temporary files
tmp_path="/tmp/$(cat /dev/urandom | tr -dc 'a-z0-9' | fold -w 16 | head -n 1)"
mkdir -p $tmp_path

pprint() {
  echo -e "[${color_purple}Dotfiles${color_off}]: $1"
}

pprint_error() {
  echo -e "[${color_purple}Dotfiles${color_off}]: ${color_red}${1}${color_off}"
  exit 1
}

# Save availability of packages as variables
command -v vim &>/dev/null && vim_exists=true
command -v git &>/dev/null && git_exists=true
command -v tmux &>/dev/null && tmux_exists=true
command -v bash &>/dev/null && bash_exists=true

# Missing & requested config check
[[ $init_vim = true && ! $vim_exists = true ]] && pprint_error "could not find vim in path"
[[ $init_tmux = true && ! $tmux_exists = true ]] && pprint_error "could not find tmux in path"
[[ $init_bash = true && ! $bash_exists = true ]] && pprint_error "could not find bash in path"

fetch_from_url_and_replace() {
  # Fetches a file from the url at $1 and puts it at $HOME/$2
  fetch_url=$1
  file_name=$2
  target_path="$HOME/$file_name"

  # Download bash config to tmp path
  pprint "Downloading ${file_name}"
  curl -s "${fetch_url}" -o "${tmp_path}/${file_name}"

  # Backup if target already exists
  if [ -f "$target_path" ]; then
    pprint "Backed up: ${file_name} -> ${file_name}.bak"
    mv $target_path "${target_path}.bak"
  fi

  # Move tmp file to final destination
  mv "${tmp_path}/${file_name}" $target_path
}

# ==========[ Bash setup ]==========
if [[ $init_bash = true ]]; then
  fetch_from_url_and_replace $bashrc_url ".bashrc"
  fetch_from_url_and_replace $bash_aliases_url ".bash_aliases"

  # Make sure that bashrc is sourced when spawning a new login shell
  pprint 'Making sure that .bash_profile contains "source ~/.bashrc"'
  pprint 'This is required by e.g. tmux to load .bashrc upon opening new sessions'
  if [ ! -f $HOME/.bash_profile ]; then
    echo 'source ~/.bashrc' > ~/.bash_profile
  else # file exists
    if ! fgrep -xq "source ~/.bashrc" ~/.bash_profile; then
      echo >> ~/.bash_profile
      echo 'source ~/.bashrc' >> ~/.bash_profile
    fi
  fi

  if command -v kubectl &>/dev/null; then
    pprint "Detected kubectl, adding auto completion to .bashrc"
    if ! fgrep -xq "source <(kubectl completion bash)" ~/.bashrc ; then
      echo >> ~/.bashrc
      echo "source <(kubectl completion bash)" >> ~/.bashrc
    fi
  fi
fi

# ==========[ Vim setup ]==========
[[ $init_vim = true ]] && fetch_from_url_and_replace $vimrc_url ".vimrc"
[[ $init_vim = true && $git_exists = true ]] && git config --global core.editor vim

# ==========[ Tmux setup ]==========
[[ $init_tmux = true ]] && fetch_from_url_and_replace $tmux_config_url ".tmux.conf"
[[ $init_tmux = true ]] && fetch_from_url_and_replace $tmux_config_url ".tmux.conf"


pprint "Done!"