# Contribuer à MCIE 7D2D Manager

- Signalez un problème dans les [Issues](https://github.com/mcie-project/mcie-7d2d-manager/issues) : version de Debian, carte ou monde, nombre de joueurs, RAM de la machine, et le journal (`sudo journalctl -u 7dtd-server -n 200` ou l'onglet Journaux du panneau).
- Proposez une amélioration par une *pull request* : un sujet par demande, textes en français.
- Vérifications avant d'envoyer : `bash -n mcie-7d2d-manager/install.sh iso/construire-iso.sh`, `python3 -m py_compile mcie-7d2d-manager/panel/app.py`, puis une construction d'ISO (`bash iso/construire-iso.sh`).
- Le panneau doit rester sans dépendance externe (Python 3 standard uniquement).
