# Historique des versions

## 1.0.7
- Correction du « délai dépassé » à la connexion : avant chaque démarrage (--prepare-start), le serveur attend que la machine ait son adresse IP, sa passerelle et un DNS qui répond (jusqu'à 2 minutes). Sans cela, au démarrage de la machine, 7 Days to Die démarrait avant le réseau et sa connexion à Steam et à Epic Online Services échouait.
- steamclient.so vérifié et réparé avant chaque démarrage (~/.steam/sdk64, ~/.steam/sdk32 et 7DaysToDieServer_Data/Plugins/x86_64). Sans ce fichier, « SteamAPI_Init() failed » : le serveur tourne mais refuse les joueurs Steam.
- Tableau de bord : nouvelle zone « Connexion des joueurs » (adresse locale, port du jeu réellement à l'écoute en TCP et UDP, erreurs Steam / EOS / port occupé relevées dans le journal). En console : `sudo mcie-diagnostic-7d2d`.
- Installation : la carte réseau à adresse fixe passe de « allow-hotplug » à « auto » (le démarrage attend le réseau) ; si un pare-feu ufw ou firewalld est actif, les ports 26900/TCP et 26900-26903/UDP sont ouverts ; service du jeu : délai de démarrage porté à 5 minutes.
- Assistant du premier démarrage : la configuration réseau saisie utilise « auto ».

## 1.0.6
- ISO : configuration réseau manuelle obligatoire pendant l'installation (adresse IP fixe, masque, passerelle et DNS demandés ; DHCP désactivé). Un serveur de jeu garde ainsi toujours la même adresse pour les redirections de ports.
- Premier démarrage : l'assistant affiche la configuration réseau (carte, adresse, passerelle, DNS) et permet de la modifier ; sans Internet, il propose « Modifier la configuration réseau ».
- Guide : étape « Réseau » de l'installation (valeurs à saisir, exemples Freebox et routeur TP-Link).

## 1.0.5
- Avant chaque démarrage (ExecStartPre --prepare-start) : serverconfig.xml est vérifié, recopié dans le dossier du serveur et start.sh régénéré, pour que le nom et le nombre de joueurs du panneau soient toujours appliqués.
- Fichier invalide : reprise de la dernière sauvegarde valide au lieu de démarrer avec les réglages par défaut (« My Game Host »).
- Guide : dépannage « délai dépassé » en ligne (redirections de ports Freebox + routeur TP-Link, NAT loopback, IPv4 fullstack).

## 1.0.4
- Panneau web sur un port propre à chaque projet : 8090/TCP (au lieu de 8091). La mise à jour d'une installation existante (`sudo sh install.sh`) applique le nouveau port automatiquement.

## 1.0.3
- Clavier : la disposition est demandée pendant l'installation de l'ISO, avec Français (AZERTY) présélectionné ; elle est appliquée au système installé (paquets console-setup et keyboard-configuration) et l'assistant du premier démarrage l'affiche, permet de la tester et de la changer avant la saisie des mots de passe.
- Correction : le numéro de version n'est plus remplacé par celui de Debian dans l'installation.

## 1.0.2
- Dépôt organisé comme MCIE Mail et MCIE Server : application dans `mcie-7d2d-manager/`, `iso/construire-iso.sh`, `iso/mcie/`, `telechargements/` (application, documentation, kit ISO, SHA256SUMS), documentation HTML et PDF, publication Git avec `publier/publier-github.bat` et `.sh`, workflow `iso.yml` (étiquette v* → ISO + Release).
- `sudo sh install.sh` fonctionne (relance automatique avec bash).
- Correction de la construction de l'ISO : reconstruction selon la méthode officielle Debian (amorçage BIOS isolinux, UEFI efi.img, clé USB hybride). La version 1.0.1 échouait à l'étape « Construction de l'ISO ».

## 1.0.1
- Release GitHub complète, créée depuis le site GitHub : la publication d'une release construit l'ISO et y ajoute les sommes SHA256, l'archive de la solution et le guide.
- Publication : test des droits d'écriture du jeton avant l'envoi, et explication claire de l'erreur « Resource not accessible by personal access token ».
- Publication sur GitHub sans Git, depuis Windows (`PUBLIER-WINDOWS.bat`, double-clic) ou Linux (`bash PUBLIER-LINUX.sh`) : envoi du dépôt, fiche GitHub et release.
- Mode d'emploi `PUBLIER.md` (Windows ou téléversement par le site).

## 1.0.0
- Première version : ISO Debian 13, écrans de calcul de la RAM, du cross-play et du monde dans l'installeur, assistant du premier démarrage, panneau web, guide.
