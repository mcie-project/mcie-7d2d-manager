#!/bin/sh
# MCIE 7D2D Manager — écrans d'information de l'installeur Debian.
# Lancé par partman/early_command (avant le partitionnement).
. /usr/share/debconf/confmodule
debconf-loadtemplate mcie /mcie-di/mcie.templates

db_fset mcie/welcome seen false
db_input critical mcie/welcome || true
db_go || true

RAMHAVE=$(awk '/MemTotal/{printf "%.1f", $2/1048576}' /proc/meminfo)
CPUS=$(grep -c ^processor /proc/cpuinfo)

db_fset mcie/crossplay seen false; db_input critical mcie/crossplay || true; db_go || true
db_get mcie/crossplay; CROSSPLAY=0; [ "$RET" = "true" ] && CROSSPLAY=1

while true; do
  db_fset mcie/players seen false; db_input critical mcie/players || true; db_go || true
  db_get mcie/players; PLAYERS=${RET:-8}
  db_fset mcie/world seen false; db_input critical mcie/world || true; db_go || true
  db_get mcie/world; WORLD=${RET:-Navezgane}

  XPNOTE=""
  if [ "$CROSSPLAY" = 1 ]; then
    if [ "$PLAYERS" -gt 8 ]; then PLAYERS=8; XPNOTE="Cross-play : nombre de joueurs ramené à 8."; fi
    if [ "$WORLD" = "RWG:10240" ]; then WORLD="RWG:8192"; XPNOTE="$XPNOTE Cross-play : monde ramené à 8K."; fi
    [ -z "$XPNOTE" ] && XPNOTE="Cross-play PS5 / Xbox Series : configuration compatible."
  fi
  case "$WORLD" in
    Navezgane) BASE=4; WORLDNAME="Navezgane (6K)" ;;
    RWG:6144) BASE=4; WORLDNAME="aléatoire 6K" ;;
    RWG:8192) BASE=5; WORLDNAME="aléatoire 8K" ;;
    *) BASE=6; WORLDNAME="aléatoire 10K" ;;
  esac
  eval "$(awk -v b="$BASE" -v p="$PLAYERS" -v h="$RAMHAVE" 'BEGIN{
    mn=b+p*0.2+1; rc=(b+p*0.4+1)*1.25; if(rc<8) rc=8;
    split("4 8 12 16 24 32 48 64 96 128",s," "); st=128; for(i=1;i<=10;i++) if(s[i]>=rc){st=s[i];break}
    printf "PMIN=%.1f PMAX=%.1f RAMMIN=%.1f RAMREC=%.1f RAMSTD=%d ", p*0.2, p*0.4, mn, rc, st;
    printf "LEVEL=%s\n", (h>=rc)?"ok":((h>=mn)?"juste":"bas") }')"
  case "$LEVEL" in
    ok) VERDICT="=> OK : la mémoire est suffisante." ;;
    juste) VERDICT="=> ATTENTION : suffisant pour lancer le jeu, mais sans marge." ;;
    *) VERDICT="=> INSUFFISANT : il manque de la mémoire pour cette configuration." ;;
  esac
  for t in mcie/requirements mcie/lowram; do
    for v in PLAYERS WORLDNAME BASE PMIN PMAX RAMMIN RAMREC RAMSTD RAMHAVE CPUS VERDICT XPNOTE; do
      eval "db_subst $t $v \"\$$v\""
    done
  done
  db_fset mcie/requirements seen false; db_input critical mcie/requirements || true; db_go || true

  [ "$LEVEL" != "bas" ] && break
  db_fset mcie/lowram seen false; db_input critical mcie/lowram || true; db_go || true
  db_get mcie/lowram; [ "$RET" = "true" ] && break
done

cat > /tmp/mcie-choice <<CONF
# Choix faits pendant l'installation de l'ISO MCIE 7D2D Manager
MCIE_PLAYERS=$PLAYERS
MCIE_WORLD=$WORLD
MCIE_CROSSPLAY=$CROSSPLAY
MCIE_RAM_LEVEL=$LEVEL
CONF
exit 0
