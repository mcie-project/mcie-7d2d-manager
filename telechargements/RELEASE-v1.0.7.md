# MCIE 7D2D Manager 1.0.7 pour Debian 13

Mise à jour corrective : **« délai dépassé » à la connexion des joueurs**, en local comme depuis Internet.

## Nouveautés

- Correction du « délai dépassé » à la connexion : avant chaque démarrage (--prepare-start), le serveur attend que la machine ait son adresse IP, sa passerelle et un DNS qui répond (jusqu'à 2 minutes). Sans cela, au démarrage de la machine, 7 Days to Die démarrait avant le réseau et sa connexion à Steam et à Epic Online Services échouait.
- steamclient.so vérifié et réparé avant chaque démarrage (~/.steam/sdk64, ~/.steam/sdk32 et 7DaysToDieServer_Data/Plugins/x86_64). Sans ce fichier, « SteamAPI_Init() failed » : le serveur tourne mais refuse les joueurs Steam.
- Tableau de bord : nouvelle zone « Connexion des joueurs » (adresse locale, port du jeu réellement à l'écoute en TCP et UDP, erreurs Steam / EOS / port occupé relevées dans le journal). En console : `sudo mcie-diagnostic-7d2d`.
- Installation : la carte réseau à adresse fixe passe de « allow-hotplug » à « auto » (le démarrage attend le réseau) ; si un pare-feu ufw ou firewalld est actif, les ports 26900/TCP et 26900-26903/UDP sont ouverts ; service du jeu : délai de démarrage porté à 5 minutes.
- Assistant du premier démarrage : la configuration réseau saisie utilise « auto ».

## Mettre à jour une installation existante

Sur le serveur, depuis le dossier de la nouvelle version :

```
sudo sh install.sh
```

La configuration, les mots de passe et les sauvegardes sont conservés. Redémarrez ensuite la machine (ou les serveurs de jeu), puis regardez la zone « Connexion des joueurs » du tableau de bord.
