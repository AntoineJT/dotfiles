# Retrouver ses onglets WezTerm

| Cas | Ce qui s'en charge | À faire |
|---|---|---|
| WezTerm quitté (Cmd+Q) puis relancé | le multiplexeur de WezTerm | rien, les process ont continué |
| Reboot ou crash du Mac | `reboot-snapshot`, lancé toutes les 5 minutes par launchd | `reboot-snapshot restore` |

Fermer un onglet le supprime vraiment : seul Cmd+Q garde tout.

## Après un reboot

```sh
reboot-snapshot restore --dry-run      # voir ce qui serait rouvert
reboot-snapshot restore                # rouvrir les sessions Claude
reboot-snapshot restore --with-shells  # rouvrir aussi les onglets sans Claude
```

Sans argument, `restore` prend le dernier snapshot d'avant le reboot tant que ses
sessions ne sont pas toutes rouvertes et que le boot date de moins de 24 heures ;
sinon le plus récent. Il affiche toujours celui qu'il prend. Pour en choisir un autre :

```sh
reboot-snapshot restore latest                 # le dernier dump, quoi qu'il arrive
ls ~/.local/state/reboot-snapshot
reboot-snapshot restore 20261216-100000-auto
```

Ne reviennent pas : les splits (chacun devient un onglet) et les process autres que Claude.
Une session déjà ouverte, à la main par exemple, n'est jamais relancée une seconde fois.

Fermer toutes ses sessions n'est pas enregistré : un dump vide pris pendant l'arrêt du
Mac effacerait sinon ce qu'il faut rouvrir. Après un crash, `restore` repropose donc les
dernières sessions ouvertes, même fermées depuis : vérifier avec `--dry-run`.

## Avant un reboot prévu

Les sauvegardes automatiques ignorent Firefox. Pour l'inclure :

```sh
reboot-snapshot dump
reboot-snapshot restore-firefox   # après le reboot, Firefox fermé, si ses onglets manquent
```

Firefox restaure normalement sa session tout seul. Une sauvegarde automatique prise
depuis ne contient pas Firefox : `restore-firefox` sans argument nomme alors le dernier
snapshot qui le contient, à repasser en argument, plutôt que de le prendre en silence.

## Si le script ne marche plus

Chaque snapshot contient un `RESTORE.md` avec la commande de chaque session :

```sh
cat ~/.local/state/reboot-snapshot/latest/RESTORE.md
cat ~/.local/state/reboot-snapshot/before-reboot/RESTORE.md   # d'avant le reboot, s'il existe
cd <dossier> && claude --resume <id>
```

## Installation

`make` dans `macOS/` pose les liens puis lance `load-agent.sh`, qui génère le plist
de l'agent depuis `com.antoinejt.reboot-snapshot.plist.in` (launchd ne développe pas
`$HOME`) et le recharge s'il a changé. Les réglages macOS le listent sous le nom
`reboot-snapshot`. À la main :

```sh
A=com.antoinejt.reboot-snapshot
macOS/load-agent.sh $A                                             # générer et charger
launchctl bootout gui/$(id -u)/$A                                  # arrêter
launchctl kickstart gui/$(id -u)/$A                                # lancer tout de suite
launchctl print gui/$(id -u)/$A | grep -E 'state|last exit'        # état
cat ~/.local/state/reboot-snapshot/auto.log                        # dernier passage
```

Après une modification du modèle : `macOS/load-agent.sh $A` (ou `make`).

## Multiplexeur

La fenêtre passe par un relais, `wezterm-mux-relay` (`proxy_command` dans `wezterm.lua`).
Sans lui, au-delà de 20 onglets, elle les affiche vides et ignore le clavier : la fenêtre
et le serveur se bloquent mutuellement (WezTerm 20240203). Il sera inutile quand
https://github.com/wezterm/wezterm/pull/7771 sera publié. Il démarre aussi le serveur.

```sh
wezterm connect unix                             # rouvrir une fenêtre sur les onglets
wezterm start --always-new-process               # ouvrir WezTerm sans le multiplexeur
wezterm cli --prefer-mux --no-auto-start list    # ce que tient le serveur
pkill -f wezterm-mux-server                      # arrêter le serveur : ferme TOUS les onglets
```

Après une mise à jour de WezTerm, le serveur garde l'ancienne version. Si la fenêtre
refuse de s'y connecter : `reboot-snapshot dump`, arrêter le serveur, relancer WezTerm,
puis `reboot-snapshot restore latest` : sans argument, `restore` peut encore prendre
le snapshot d'avant un reboot récent.

## Tests

```sh
python3 -m unittest tests/*_test.py   # depuis la racine du dépôt
```
