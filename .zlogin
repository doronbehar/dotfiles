#!/bin/zsh

if [[ ! -z "$MSYSTEM" ]]; then
	# Otherwise, msys2's ssh takes precedence and we wish to use the same truely
	# Windows native implementation - mainly for the `ssh-agent.exe` running as a
	# system service.
	export PATH="/c/Program Files/OpenSSH:$PATH"
fi

if [[ -f "$HOME/.local/share/zsh/login/${HOST}" ]]; then
	source "$HOME/.local/share/zsh/login/${HOST}"
fi

# vim:ft=zsh:foldmethod=marker
