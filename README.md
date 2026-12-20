<p align="center"><img src="artwork/wallpaper-1920x1080.png" alt="MCIE 7D2D Manager" width="100%"></p>

# MCIE 7D2D Manager 1.0.7 pour Debian 13

Serveur dédié **7 Days to Die** complet pour Debian 13 « trixie » : ISO d'installation prête à l'emploi, assistant du premier démarrage, panneau web d'administration en français. Projet communautaire — Serge Martins · Martins & Cie · inframcie.fr

Dépôt : https://github.com/mcie-project/mcie-7d2d-manager · ISO : [Releases](https://github.com/mcie-project/mcie-7d2d-manager/releases) · Problèmes : [Issues](https://github.com/mcie-project/mcie-7d2d-manager/issues) · compte GitHub mcie-project

**Nouveau en 1.0.7** : correction du « délai dépassé » à la connexion. Le serveur attend que le réseau soit prêt avant de démarrer, et steamclient.so est vérifié puis réparé avant chaque démarrage. Le tableau de bord affiche une zone « Connexion des joueurs » (ports réellement à l'écoute, erreurs Steam / EOS), aussi disponible en console avec `sudo mcie-diagnostic-7d2d`. Si un pare-feu est actif, l'installation ouvre les ports du jeu. **En 1.0.6** : installation de l'ISO avec configuration réseau manuelle obligatoire (adresse IP fixe, masque, passerelle, DNS ; plus de DHCP), et vérification ou modification du réseau par l'assistant du premier démarrage. **En 1.0.5** : avant chaque démarrage, serverconfig.xml (nom, joueurs…) est vérifié puis recopié dans le dossier du serveur ; une configuration invalide est remplacée par la dernière sauvegarde valide au lieu de démarrer avec « My Game Host » ; nouvelle section de dépannage « délai dépassé ». **En 1.0.4** : le panneau web passe sur le port **8090** (`http://IP:8090`) ; une installation existante passe automatiquement sur ce port lors de la mise à jour. **En 1.0.3** : le clavier de l'installation est celui de l'ordinateur (AZERTY français présélectionné, autre disposition au choix), vérifié au premier démarrage. **En 1.0.2** : construction de l'ISO corrigée (méthode officielle Debian, avec deux méthodes de secours) ; dépôt organisé comme MCIE Mail et MCIE Server (dossier `telechargements/`, documentation HTML et PDF, publication avec `publier/`). Historique : [CHANGELOG.md](CHANGELOG.md).

## Sommaire
1. [Les sous-projets](#1-les-sous-projets)
2. [Configuration requise et RAM par joueur](#2-configuration-requise-et-ram-par-joueur)
3. [Démarrage rapide](#3-démarrage-rapide)
4. [Créer l'ISO](#4-créer-liso)
5. [Documentation](#5-documentation)
6. [Téléchargements](#6-téléchargements)
7. [Publier sur GitHub](#7-publier-sur-github)
8. [Arborescence du dépôt](#8-arborescence-du-dépôt)
9. [Ports et sécurité](#9-ports-et-sécurité)
10. [Contribuer, licence](#10-contribuer-licence)

## 1. Les sous-projets

| Sous-projet | Rôle | Dossier | Adresse |
|---|---|---|---|
| MCIE 7D2D Manager 1.0.7 | panneau web d'administration du serveur 7 Days to Die : tout le serverconfig.xml en français avec recherche, vérificateur de cross-play consoles, mods (.zip), console telnet, journaux, copies de sécurité, branche Steam, mise à jour en un clic, calculateur de RAM | `mcie-7d2d-manager/` | http://IP:8090 |
| ISO MCIE 7D2D Manager | Debian 13 net install + la solution ; écrans de calcul de la RAM dans l'installeur ; assistant du premier démarrage (SteamCMD, jeu, panneau) | `iso/` | `mcie-7d2d-manager-1.0.7-debian13-amd64.iso` |
| Documentation | guide complet : Markdown, HTML, PDF | `docs/` | panneau › onglets d'aide |

Composants : Debian 13, SteamCMD (application Steam 294420), systemd (services `7dtd-server` et `mcie-7d2d-panel`). Le panneau est écrit en Python 3, sans dépendance externe.

## 2. Configuration requise et RAM par joueur

Exemple : 8 joueurs sur un monde 8K : **7,6 Go minimum**, **12 Go conseillés** ; 30 joueurs : 12 Go minimum, 24 Go conseillés. Le calcul complet (RAM par joueur, par carte ou monde, par mod), le tableau récapitulatif et le processeur conseillé sont dans le [guide, section 2](docs/GUIDE-MCIE-7D2D.md#2-configuration-requise). Ce calcul est aussi affiché pendant l'installation de l'ISO et dans le panneau.

**Plateformes :** PC Steam ; PS5 et Xbox Series X|S avec le cross-play (8 joueurs maximum, EasyAntiCheat actif, aucun mod, monde 8K maximum). PS4, Xbox One et Switch : non.

## 3. Démarrage rapide

**Avec l'ISO (recommandé) :** téléchargez l'ISO dans les [Releases](https://github.com/mcie-project/mcie-7d2d-manager/releases), copiez-la sur une clé USB (Rufus en mode DD, balenaEtcher, Ventoy ou `dd`), démarrez dessus et suivez les écrans. Au premier démarrage, tout s'installe seul (journal : `sudo tail -f /var/log/mcie-7d2d-install.log`). Panneau : `http://IP:8090`, utilisateur `admin`.

**Sur un Debian 13 existant :**
```
unzip mcie-7d2d-manager-1.0.7-debian13.zip && cd mcie-7d2d-manager-1.0.7 && sudo sh install.sh --with-game --players 8 --world RWG:8192 --crossplay --start
```
Relancer `sudo sh install.sh` met à jour une installation existante (configuration, mots de passe et sauvegardes conservés).

## 4. Créer l'ISO

Sur une machine Debian / Ubuntu / WSL :
```
sudo apt-get install xorriso cpio gzip curl
wget https://cdimage.debian.org/debian-cd/current/amd64/iso-cd/debian-13.X.0-amd64-netinst.iso   # dernière 13.x
bash iso/construire-iso.sh debian-13.X.0-amd64-netinst.iso
# → dist/mcie-7d2d-manager-1.0.7-debian13-amd64.iso + .sha256 (démarrage BIOS et UEFI)
```
Sans cloner le dépôt : le kit `telechargements/mcie-7d2d-manager-iso-kit-1.0.7-debian13.zip` contient tout. **GitHub Actions** : *Actions › ISO › Run workflow*, ou une étiquette `v*` : l'ISO est jointe à la Release. Une ISO dépasse la limite de 100 Mo par fichier de GitHub : elle est publiée dans les Releases ([iso/ISO-RELEASES.md](iso/ISO-RELEASES.md)), pas dans le dépôt.

## 5. Documentation

| Document | Pour | Markdown | HTML | PDF |
|---|---|---|---|---|
| Guide MCIE 7D2D Manager (configuration requise, RAM par joueur, plateformes, installation, panneau, ports, dépannage) | tous | [MD](docs/GUIDE-MCIE-7D2D.md) | [HTML](docs/html/GUIDE-MCIE-7D2D.html) | [PDF](docs/pdf/GUIDE-MCIE-7D2D.pdf) |
| Présentation du projet | administrateurs, formateurs | [PROJET.md](PROJET.md) | | |

Régénérer la documentation et les téléchargements : `pip install weasyprint` puis `bash scripts/construire-telechargements.sh`.

## 6. Téléchargements

Dossier [`telechargements/`](telechargements/) (aussi joint à chaque Release) :

| Fichier | Contenu |
|---|---|
| `mcie-7d2d-manager-1.0.7-debian13.zip` | l'application prête à installer sur une Debian 13 existante (`sudo sh install.sh`) |
| `mcie-7d2d-manager-1.0.7-debian13-documentation-pdf-html.zip` | la documentation en Markdown, HTML et PDF |
| `mcie-7d2d-manager-iso-kit-1.0.7-debian13.zip` | le kit pour construire l'ISO sur n'importe quelle machine Debian / Ubuntu / WSL |
| `SHA256SUMS` | sommes de contrôle |

## 7. Publier sur GitHub

Comme pour MCIE Mail et MCIE Server, avec Git seulement (voir [PUBLIER.md](PUBLIER.md)) :
- **Windows** : mettez `MCIE-7D2D-Manager-1.0.7-Debian13-depot-github-final.zip` à côté de `publier/publier-github.bat` et double-cliquez dessus. La connexion GitHub s'ouvre dans le navigateur.
- **Linux** : `sh publier/publier-github.sh MCIE-7D2D-Manager-1.0.7-Debian13-depot-github-final.zip`

L'étiquette `v1.0.7` envoyée par le script lance la construction de l'ISO ; la Release est créée toute seule avec l'ISO et les téléchargements.

## 8. Arborescence du dépôt

```
mcie-7d2d-manager/                     l'application : install.sh + panel/ (panneau web)
iso/construire-iso.sh      construction de l'ISO (3 méthodes, vérification BIOS + UEFI)
iso/preseed.cfg            préconfiguration de l'installeur Debian
iso/mcie/                  écrans de l'installeur, assistant du premier démarrage, thème des menus
docs/                      guide (Markdown), docs/html/, docs/pdf/
telechargements/           zips prêts à installer, kit ISO, SHA256SUMS
publier/                   publication sur GitHub (Windows : .bat, Linux : .sh)
artwork/                   fond d'écran, menus de démarrage, bandeau (illustration originale)
scripts/                   génération de l'illustration, de la documentation et des téléchargements
.github/workflows/iso.yml  ISO + Release à chaque étiquette v*
```

## 9. Ports et sécurité

À rediriger sur la box : 26900/TCP+UDP, 26901-26903/UDP (telnet 8081/TCP : réseau local seulement). Le panneau (8090/TCP) reste sur le réseau local ou derrière un VPN. Le panneau ne peut que démarrer et arrêter le service du jeu (règle sudo limitée) ; mot de passe haché (PBKDF2), protection CSRF, copies de sécurité avant chaque enregistrement.

## 10. Contribuer, licence

Voir [CONTRIBUTING.md](CONTRIBUTING.md). Licence MIT. 7 Days to Die est une marque de son éditeur ; ce projet n'est ni affilié ni approuvé par lui. Le jeu est téléchargé depuis Steam sur votre machine. L'illustration est une création originale.
