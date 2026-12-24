<p align="center"><img src="artwork/wallpaper-1920x1080.png" alt="MCIE 7D2D Manager" width="100%"></p>

# MCIE 7D2D Manager 2.0.1 pour Debian 13

Serveur dédié **7 Days to Die** pour Debian 13 « trixie » : ISO d'installation prête à l'emploi, assistant du premier démarrage et **panneau web** `http://IP:8090` en français (utilisateur `admin`).

Projet de Serge Martins · Martins & Cie · [inframcie.fr](https://inframcie.fr) · [LinkedIn](https://www.linkedin.com/in/serge-martins-142507a3) · compte GitHub [mcie-project](https://github.com/mcie-project)

## Télécharger

Tout est dans les **[Releases](https://github.com/mcie-project/mcie-7d2d-manager/releases/latest)** :

| Fichier | Pour |
|---|---|
| `mcie-7d2d-manager-2.0.1-debian13-amd64.iso` | installer une machine neuve (clé USB : Rufus en mode DD, Ventoy ou `dd`) |
| `mcie-7d2d-manager-2.0.1-debian13.zip` | installer sur une Debian 13 existante |
| `mcie-7d2d-manager-2.0.1-debian13-documentation-pdf-html.zip` | le guide en HTML et PDF |
| `mcie-7d2d-manager-iso-kit-2.0.1-debian13.zip` | construire l'ISO soi-même |

## Installer

**Avec l'ISO (recommandé) :** démarrez sur la clé USB et suivez les écrans (adresse IP fixe, clavier AZERTY présélectionné). Au premier démarrage tout s'installe seul (journal : `sudo tail -f /var/log/mcie-7d2d-install.log`). Ouvrez ensuite le **panneau web** `http://IP:8090`.

**Sur une Debian 13 existante :**
```
unzip mcie-7d2d-manager-2.0.1-debian13.zip && cd mcie-7d2d-manager-2.0.1
sudo sh install.sh --with-game --players 8 --world RWG:8192 --crossplay --start
```
Relancer `sudo sh install.sh` d'une nouvelle version **met à jour** l'installation (réglages, mots de passe, mondes et personnages conservés).

## À savoir

- **Mémoire :** 8 joueurs sur un monde 8K : **7,6 Go minimum**, **12 Go conseillés**. Calcul détaillé dans le [guide](docs/GUIDE-MCIE-7D2D.md), pendant l'installation et dans le panneau.
- **Joueurs :** PC Steam ; PS5 et Xbox Series X|S en cross-play (8 joueurs maximum, sans mod).
- **Ports :** 26900/TCP+UDP et 26901-26903/UDP (jeu) à rediriger sur la box ; 8090/TCP (panneau) et 8081/TCP (telnet) : réseau local uniquement.
- **Services :** `7dtd-server` (jeu) et `mcie-7d2d-panel` (panneau).

## Correctifs

Tous les correctifs depuis la première version (le plus récent en premier). Les anciennes versions restent téléchargeables dans les [Releases](https://github.com/mcie-project/mcie-7d2d-manager/releases) ; pour ajouter l'ISO à une ancienne version : onglet **Actions › Release › Run workflow**, version voulue (ex. `v1.0.7`).

### Version 2.0.1
- Release : elle est créée dès l'envoi de l'étiquette (texte, application, documentation, kit ISO), puis l'ISO y est ajoutée quand elle est prête (20 à 30 minutes). Avant, la Release n'apparaissait qu'à la toute fin, et pas du tout si l'ISO échouait.
- ISO des anciennes versions : Actions › Release › Run workflow, avec la version voulue (ex. v1.0.7), fabrique l'ISO de n'importe quelle version et l'ajoute à sa Release. Sans version indiquée : la plus récente.
- Fabrication de l'ISO plus fiable : téléchargement de la netinst Debian 13 avec deux adresses et des reprises, envoi de l'ISO avec trois essais ; en cas d'échec, la Release l'indique avec la marche à suivre.

### Version 2.0.0
- Dépôt simplifié : moins de fichiers (README unique, plus de doublons .txt ni de zips dans le dépôt) ; la documentation HTML/PDF, les zips et l'ISO sont fabriqués par GitHub Actions (workflow unique « Release ») et joints à la Release. Les anciennes versions restent disponibles : historique, étiquettes v1.x et Releases conservés.
- Publication corrigée : un seul script publier-github.bat / .sh pour les quatre projets ; chaque zip est publié dans SON dépôt, reconnu d'après le contenu du zip (avant, des scripts de même nom pouvaient se remplacer dans Téléchargements et tout envoyer vers ARK Server Manager). Le script rétablit l'historique des anciennes versions s'il avait été retiré. Fichier .bat avec fins de ligne Windows (CRLF).
- Reprend toutes les corrections de la 1.0.7 (réglages conservés au redémarrage, personnages enregistrés avant chaque arrêt, message Steam corrigé, réseau local, clavier identique à chaque démarrage).

### Version 1.0.7
- Message Steam au démarrage corrigé (« [S_API FAIL] SteamAPI_Init() failed », « steamclient.so » introuvable) : avant chaque démarrage, steam_appid.txt (251570) est créé et ~/.steam/sdk64 et sdk32 pointent vers le steamclient.so de SteamCMD ou du jeu ; le serveur s'authentifie correctement auprès de Steam (liste des serveurs, LAN, identité des joueurs).
- Personnages conservés : avant chaque arrêt (panneau, portail, extinction), le monde est enregistré et le serveur arrêté proprement par telnet (saveworld puis shutdown, ExecStop). Un arrêt brutal pouvait faire perdre le personnage.
- PersistentPlayerProfiles activé (chaque joueur retrouve toujours le même personnage), UserDataFolder fixé et GameName toujours écrit : ajoutés automatiquement avant le démarrage s'ils manquent, sans changer la partie existante.
- Copie de sécurité des personnages (dossiers Player) avant chaque démarrage, 10 dernières gardées dans /var/lib/mcie-7d2d/sauvegardes-personnages. Avertissement dans le panneau : changer le nom de la partie, le monde, la graine ou la taille démarre une nouvelle partie.
- Réseau local : nouvelle ligne « Réseau local (LAN) » dans le tableau de bord (adresse, port, onglet LAN ou « Se connecter à l'IP ») ; fichier ports.json lu par le portail du Volume 1.
- Clavier identique à chaque démarrage : la disposition choisie à l'installation de l'ISO (AZERTY français par défaut) est réappliquée par le service mcie-clavier sur toutes les consoles, et enregistrée dans l'initramfs ; elle ne revient plus en QWERTY.

### Version 1.0.6
- ISO : configuration réseau manuelle obligatoire pendant l'installation (adresse IP fixe, masque, passerelle et DNS demandés ; DHCP désactivé). Un serveur de jeu garde ainsi toujours la même adresse pour les redirections de ports.
- Premier démarrage : l'assistant affiche la configuration réseau (carte, adresse, passerelle, DNS) et permet de la modifier ; sans Internet, il propose « Modifier la configuration réseau ».
- Guide : étape « Réseau » de l'installation (valeurs à saisir, exemples Freebox et routeur TP-Link).

### Version 1.0.5
- Avant chaque démarrage (ExecStartPre --prepare-start) : serverconfig.xml est vérifié, recopié dans le dossier du serveur et start.sh régénéré, pour que le nom et le nombre de joueurs du panneau soient toujours appliqués.
- Fichier invalide : reprise de la dernière sauvegarde valide au lieu de démarrer avec les réglages par défaut (« My Game Host »).
- Guide : dépannage « délai dépassé » en ligne (redirections de ports Freebox + routeur TP-Link, NAT loopback, IPv4 fullstack).

### Version 1.0.4
- Panneau web sur un port propre à chaque projet : 8090/TCP (au lieu de 8091). La mise à jour d'une installation existante (`sudo sh install.sh`) applique le nouveau port automatiquement.

### Version 1.0.3
- Clavier : la disposition est demandée pendant l'installation de l'ISO, avec Français (AZERTY) présélectionné ; elle est appliquée au système installé (paquets console-setup et keyboard-configuration) et l'assistant du premier démarrage l'affiche, permet de la tester et de la changer avant la saisie des mots de passe.
- Correction : le numéro de version n'est plus remplacé par celui de Debian dans l'installation.

### Version 1.0.2
- Dépôt organisé comme MCIE Mail et MCIE Server : application dans `mcie-7d2d-manager/`, `iso/construire-iso.sh`, `iso/mcie/`, `telechargements/` (application, documentation, kit ISO, SHA256SUMS), documentation HTML et PDF, publication Git avec `publier/publier-github.bat` et `.sh`, workflow `iso.yml` (étiquette v* → ISO + Release).
- `sudo sh install.sh` fonctionne (relance automatique avec bash).
- Correction de la construction de l'ISO : reconstruction selon la méthode officielle Debian (amorçage BIOS isolinux, UEFI efi.img, clé USB hybride). La version 1.0.1 échouait à l'étape « Construction de l'ISO ».

### Version 1.0.1
- Release GitHub complète, créée depuis le site GitHub : la publication d'une release construit l'ISO et y ajoute les sommes SHA256, l'archive de la solution et le guide.
- Publication : test des droits d'écriture du jeton avant l'envoi, et explication claire de l'erreur « Resource not accessible by personal access token ».
- Publication sur GitHub sans Git, depuis Windows (`PUBLIER-WINDOWS.bat`, double-clic) ou Linux (`bash PUBLIER-LINUX.sh`) : envoi du dépôt, fiche GitHub et release.
- Mode d'emploi `PUBLIER.md` (Windows ou téléversement par le site).

### Version 1.0.0
- Première version : ISO Debian 13, écrans de calcul de la RAM, du cross-play et du monde dans l'installeur, assistant du premier démarrage, panneau web, guide.


## Le dépôt

| Dossier | Contenu |
|---|---|
| `mcie-7d2d-manager/` | l'application (`install.sh`, panneau web) |
| `iso/` | construction de l'ISO : `bash iso/construire-iso.sh debian-13.X.0-amd64-netinst.iso` |
| `docs/` | le guide complet ([GUIDE-MCIE-7D2D.md](docs/GUIDE-MCIE-7D2D.md)) et le texte de la Release |
| `publier/` | publication sur GitHub depuis Windows ou Linux ([mode d'emploi](publier/LISEZ-MOI.md)) |
| `scripts/`, `.github/` | fabrication automatique de la Release (documentation, zips, ISO) à chaque étiquette `v*` |

Historique : [CHANGELOG.md](CHANGELOG.md) · Licence : [LICENSE](LICENSE) · Problèmes : [Issues](https://github.com/mcie-project/mcie-7d2d-manager/issues)
