#!/bin/bash
#
# Initialization script for vim, git, bash and tmux
#

# Exit on fail
set -e

# Set which features to init
init_bash=true
init_vim=true
init_git=true
init_tmux=true

# Links to configuration files
gist_url='https://gist.githubusercontent.com/sebnyberg/92587e2423feabc02156e600781e90ac'

vimrc_url="${gist_url}/raw/.vimrc"
bashrc_url="${gist_url}/raw/.bashrc"
bash_aliases_url="${gist_url}/raw/.bash_aliases"
tmux_config_url="${gist_url}/raw/.tmux.conf"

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

# Set which features should be installed
if [ $bash_exists = true ]; then
  pprint "could not find bash in path, skipping..."
  init_bash=false
fi

if [ $vim_exists = true ]; then
  pprint "could not find vim in path, skipping..."
  init_vim=false
fi

if [ $tmux_exists = true ]; then
  pprint "could not find tmux in path, skipping..."
  init_tmux=false
fi

if [ $git_exists = true ]; then
  pprint "could not find git in path, skipping..."
  init_git=false
fi

# # Missing & requested config check
# [[ $init_vim = true && ! $vim_exists = true ]] && pprint_error "could not find vim in path"
# [[ $init_tmux = true && ! $tmux_exists = true ]] && pprint_error "could not find tmux in path"
# [[ $init_bash = true && ! $bash_exists = true ]] && pprint_error "could not find bash in path"
# [[ $init_git = true && ! $git_exists = true ]] && pprint_error "could not find git in path"

fetch_from_url_and_replace() {
  # Fetches a file from the url at $1 and puts it at $HOME/$2
  fetch_url=$1
  file_name=$2
  target_path="$HOME/$file_name"

  # Download bash config to tmp path
  pprint "Fetching ${file_name}"
  curl -s "${fetch_url}" -o "${tmp_path}/${file_name}"

  # Backup if target already exists
  if [ -f "$target_path" ]; then
    pprint "Backed up existing ${file_name} to ${file_name}.bak"
    mv $target_path "${target_path}.bak"
  fi

  # Move tmp file to final destination
  mv "${tmp_path}/${file_name}" $target_path
}

# ==========[ Bash setup ]==========
[ $init_bash = true ] && fetch_from_url_and_replace $bashrc_url ".bashrc"
[ $init_bash = true ] && fetch_from_url_and_replace $bash_aliases_url ".bash_aliases"

# ==========[ Vim setup ]==========
[ $init_vim = true ] && fetch_from_url_and_replace $vimrc_url ".vimrc"

# ==========[ Tmux setup ]==========
[ $init_tmux = true ] && fetch_from_url_and_replace $tmux_config_url ".tmux.conf"

# ==========[ Git setup ]==========
[[ $init_git = true && $init_vim = true ]] && git config --global core.editor vim

pprint "Done!"