# MCIE 7D2D Manager — présentation du projet

## Le but
Héberger soi-même un serveur dédié **7 Days to Die** sous Debian 13, sans être expert de Linux ni de SteamCMD : une ISO s'installe sur un PC, un mini-PC ou une machine virtuelle, puis un panneau web en français pilote tout.

## Les briques
| Brique | Rôle |
|---|---|
| ISO Debian 13 | netinst officielle + préconfiguration (français, clavier, fuseau) + écrans MCIE avant le partitionnement : configuration requise, nombre de joueurs, carte ou monde, calcul de la RAM et verdict |
| Assistant du premier démarrage | vérification d'Internet, nouveau calcul de la RAM, fichier d'échange si besoin, mot de passe du panneau, SteamCMD, téléchargement du jeu, démarrage |
| `install.sh` | installation et mise à jour sur une Debian 13 existante : utilisateur système, services systemd, règle sudo limitée, configuration initiale du jeu |
| Panneau web (`panel/`) | Python 3 sans dépendance : réglages du jeu en français, lancement, mods, console d'administration, journaux, mises à jour, copies de sécurité, calculateur de RAM |

## Le calcul de la RAM
Le même calcul est utilisé dans l'installeur, l'assistant, `install.sh` et le panneau : mémoire de la carte ou du monde, plus la mémoire par joueur connecté, plus Debian, avec 25 % de marge pour la valeur conseillée. Détails et tableaux : [guide, section 2](docs/GUIDE-MCIE-7D2D.md#2-configuration-requise).

## Sécurité
Le panneau tourne sous un compte système dédié, ne peut que démarrer et arrêter le service du jeu, protège ses formulaires contre le CSRF et garde le mot de passe haché (PBKDF2). Les ports d'administration restent sur le réseau local.

## Publication
Dépôt GitHub `mcie-project/mcie-7d2d-manager` ; chaque étiquette `vX.Y.Z` construit l'ISO et publie la Release avec les téléchargements (`publier/`, `.github/workflows/iso.yml`).
