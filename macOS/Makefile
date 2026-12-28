.PHONY: all delete

# WezTerm ne suit pas les symlinks pour son image de fond : elle est copiée dans
# $HOME, donc exclue du stow. --ignore matche des basenames, pas des chemins.
STOW := stow --verbose --no-folding --target=$$HOME --ignore='doom_white_terminal_bg\.jpg'

# Sauvegarde automatique des sessions Claude Code : voir REBOOT.md
AGENT := com.antoinejt.reboot-snapshot
DOMAIN := gui/$$(id -u)

all:
	command -v stow >/dev/null 2>&1 || brew install stow
	$(STOW) --restow */
	cd ../common && $(STOW) --restow */
	cp ../common/wezterm/doom_white_terminal_bg.jpg ~
	./load-agent.sh $(AGENT)

delete:
	launchctl bootout $(DOMAIN)/$(AGENT) 2>/dev/null || true
	rm -f ~/Library/LaunchAgents/$(AGENT).plist
	$(STOW) --delete */
	cd ../common && $(STOW) --delete */
	rm -f ~/doom_white_terminal_bg.jpg
