# iso/ — l'ISO MCIE 7D2D Manager

| Fichier | Rôle |
|---|---|
| `construire-iso.sh` | construit `dist/mcie-7d2d-manager-<version>-debian13-amd64.iso` à partir de la netinst Debian 13 officielle |
| `preseed.cfg` | préconfiguration de l'installeur (langue, clavier, fuseau, miroir, logiciels, copie de la solution) |
| `mcie/mcie-ask.sh`, `mcie/mcie.templates` | écrans MCIE avant le partitionnement : configuration requise, joueurs, carte ou monde, calcul de la RAM |
| `mcie/mcie-firstboot.sh`, `mcie/mcie-firstboot.service` | assistant du premier démarrage |
| `mcie/theme/` | images des menus de démarrage |

```
sudo apt-get install xorriso cpio gzip curl
bash iso/construire-iso.sh debian-13.X.0-amd64-netinst.iso
```
Trois méthodes d'assemblage sont essayées dans l'ordre ; l'ISO n'est gardée que si elle contient bien les 2 images de démarrage (BIOS et UEFI). Journal : `dist/*.iso.log`.
