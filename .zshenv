#!/bin/zsh

# {{{1 Default IFS
export DEFAULT_IFS="$IFS"

# {{{1 HOST - from some reason this is not exported by deafult
export HOST

# {{{1 SSH_ORIGINAL_TERM - used by my ssh configs - part of the environment that's set
export SSH_ORIGINAL_TERM="$TERM"

# {{{1 Misc
# translate-shell
export HOME_LANG=he
export TARGET_LANG=he
# Pistol (https://github.com/doronbehar/pistol)
export PISTOL_CHROMA_STYLE=monokai
# GCC
export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'
# Go
export GOPATH=$HOME/.go

# {{{1 `insert2PATH`: function to insert (in the beginning) of $PATH a directory only if it doesn't exist already.
insert2PATH(){
	# Simple test to mitigate duplications
	if [[ ! $PATH =~ "$1" ]]; then
		PATH="$1"":""$PATH"
	fi
}

insert2PATH "$HOME/.local/bin"
insert2PATH "${ZDOTDIR:-$HOME}/.bin"
if [[ -d "$HOME/.nix-profile/bin" ]]; then
	insert2PATH "$HOME/.nix-profile/bin"
fi
insert2PATH "$GOPATH/bin"

# {{{1 `_command_exists`: Show if a command exists
# Taken from http://stackoverflow.com/a/592649/4935114
_command_exists () {
	type "$1" &> /dev/null ;
}

# - {{{1 VISUAL/EDITOR
if _command_exists nvim; then
	# Older versions of neovim use NVIM_LISTEN_ADDRESS
	if [ -z "${NVIM_LISTEN_ADDRESS+1}" ] && [ -z "${NVIM+1}" ]; then
		export EDITOR="nvim"
		# Default to soft wrapping, `:ManHW` is defined in case hardwrapping is needed
		export MANWIDTH=999
		export MANPAGER="$EDITOR +Man!"
		function manhw() {
			env MANWIDTH=$COLUMNS man "$@"
		}
		export GIT_EDITOR="$EDITOR"
	else
		# Only git needs to know when the editor exits
		export GIT_EDITOR="nvr --remote-silent --remote-wait"
		export EDITOR="nvr"
		export MANPAGER="$EDITOR -c 'set ft=man' -"
	fi
	export SUDO_EDITOR="$EDITOR"
elif _command_exists vim; then
	export EDITOR="vim"
	export MANPAGER="$EDITOR -M +MANPAGER -"
	export GIT_EDITOR="$EDITOR"
	export SUDO_EDITOR="env VIM=${HOME}/.vim $EDITOR"
else
	echo WARNING: Did not find an \$EDITOR to set as \$VISUAL - \$PATH is: >&2
	echo $PATH >&2
	# taken from wiki.archlinux.org
	export MANPAGER=env\ LESS_TERMCAP_mb=$'\E[01;31m'\ LESS_TERMCAP_md=$'\E[01;38;5;74m'\ LESS_TERMCAP_me=$'\E[0m'\ LESS_TERMCAP_se=$'\E[0m'\ LESS_TERMCAP_so=$'\E[38;5;246m'\ LESS_TERMCAP_ue=$'\E[0m'\ LESS_TERMCAP_us=$'\E[04;38;5;146m'\ less
fi
export VISUAL="$EDITOR"

if [[ ! -z "$TMUX" ]]; then
	export CLAUDE_CODE_DISABLE_ALTERNATE_SCREEN=1
	export CLAUDE_CODE_NO_FLICKER=1
fi

# - {{{1 Pager and info 
if _command_exists delta; then
	export GIT_PAGER="delta"
fi
export PAGER="less"
export LESS="-X -x4 -r -i"
export LESSHISTFILE="${HOME}/.local/share/less-history"
export INFO_PRINT_COMMAND="${HOME}/.bin/info-print"

# - {{{1 FZF
export FZF_DEFAULT_OPTS="--history=$HOME/.local/share/fzf/history"

# {{{1 load credentials, only if needed
if [[ -z "$__CREDENTIALS_SET" ]]; then
	source ~/.credentials
fi

# - {{{1 msys2 / wsl dependent variables
if [[ ! -z "$MSYSTEM" ]]; then
	# Otherwise it builds the PATH from scratch and resets ZSH's
	export MSYS2_PATH_TYPE=inherit
	# Don't replace symlinks with copies.. Raise an error in case that's impossible
	export MSYS=winsymlinks:nativestrict
	# Instead of maintaining symlinks to `~/.local/bin/`, we prefer to do this per
	# tool:
	insert2PATH "$HOME/repos/git-fzf"
	insert2PATH "$HOME/repos/tmux-url-select"
	insert2PATH "$HOME/repos/direnv"
	# For claude-code
	insert2PATH "/c/Users/$USERNAME/.local/bin"
	# Again, symlinks are a headache
	export CLAUDE_CONFIG_DIR="$HOME/.files/.claude"
	# This fixes a delicate issue with fzf-tab's previews happening when: fzf-tab
	# calls fzf, which in turn uses `SHELL=$ZSH_NAME` to spawn preview commands.
	# Usually `ZSH_NAME=zsh`, but ucrt64 fzf can't use that as a SHELL, since it is
	# not aware of pure msys2 executables.
	ZSH_NAME=/usr/bin/zsh
fi
# Browser (for xdg-open) & clipboard (for various programs)
if [[ ! -z "$MSYSTEM" || -f /etc/wsl.conf ]]; then
	export BROWSER="/mnt/c/Program Files/Mozilla Firefox/firefox.exe"
else
	export BROWSER="firefox"
fi

if [[ -z "$MSYSTEM" ]]; then
	# on msys2 we use Windows' native OpenSSH auth agent etc.
	export SSH_AUTH_SOCK="${HOME}/.ssh/agent.socket"
	# Wayland - should work as is on most systems - including from wsl. If
	# not, debug this or use system local env at ~/.local/share/zsh/env/$HOST
	# https://wiki.archlinux.org/index.php/Wayland
	export QT_QPA_PLATFORM=wayland
	export SDL_VIDEODRIVER=wayland
	export CLUTTER_BACKEND=wayland
	# https://wiki.archlinux.org/index.php/Firefox#Wayland
	export MOZ_ENABLE_WAYLAND=1
fi

if [[ ! -z "$MSYSTEM" || -f /etc/wsl.conf ]]; then
	export GIT_FZF_CLIPBOARD_COMMAND="tcp-clip-set"
else
	export GIT_FZF_CLIPBOARD_COMMAND="wl-copy"
fi
# For https://github.com/doronbehar/tmux-url-select
export TMUX_URL_SELECT_CLIP_CMD="$GIT_FZF_CLIPBOARD_COMMAND"

# {{{1 Control what pinentry program is going to be used, using the wrapper at ~/.bin/pinentry
if _command_exists gpg && tty -s; then
	if _command_exists pinentry-curses; then
		PINENTRY_USER_DATA="curses"
	elif _command_exists pinentry-tty; then
		PINENTRY_USER_DATA="tty"
	else
		PINENTRY_USER_DATA=""
	fi
	export PINENTRY_USER_DATA
fi

# {{{1 Nix stuff
if _command_exists nix; then
	# These are installed a bit more declaratively, see:
	# https://github.com/doronbehar/.local_share_gh_extensions
	#
	# NOTE: That repo is not a submodule of my dotfiles repository, since the
	# symlinks there should be relative, and their targets will become invalid if
	# the repo is located in e.g `~/.files/.local/share/gh/extensions`.
	export GH_NO_EXTENSION_UPDATE_NOTIFIER=1
fi

# - {{{1 local environmental variables
if [[ -f "$HOME/.local/share/zsh/env/${HOST}" ]]; then
	source "$HOME/.local/share/zsh/env/${HOST}"
fi

# - {{{1
# vim:ft=zsh:foldmethod=marker
