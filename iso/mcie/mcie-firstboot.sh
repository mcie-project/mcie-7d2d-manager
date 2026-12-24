#!/usr/bin/env bash
# ============================================================================
#  MCIE 7D2D Manager — assistant du premier démarrage (console tty1)
#  Installe SteamCMD, télécharge le serveur 7 Days to Die et configure le panneau web.
# ============================================================================
set -uo pipefail
export NEWT_COLORS='root=,black window=,black border=red,black title=red,black textbox=white,black button=white,red actbutton=white,red entry=white,black checkbox=white,black actlistbox=white,red listbox=white,black'
export TERM=linux
SRC=/opt/mcie-7d2d-installer
CONF=/etc/mcie-7d2d/install.conf
LOG=/var/log/mcie-7d2d-install.log
T="MCIE 7D2D Manager"
W=74

chvt 1 2>/dev/null || true
clear

# --- Clavier : le même que pendant l'installation (AZERTY français par défaut)
kbd_apply() { setupcon --force --save >/dev/null 2>&1 || setupcon >/dev/null 2>&1 || true; }
kbd_name() {
  local l v
  l=$(sed -n 's/^XKBLAYOUT="\{0,1\}\([^"]*\)"\{0,1\}/\1/p' /etc/default/keyboard 2>/dev/null | head -n1)
  v=$(sed -n 's/^XKBVARIANT="\{0,1\}\([^"]*\)"\{0,1\}/\1/p' /etc/default/keyboard 2>/dev/null | head -n1)
  case "$l" in
    fr) case "$v" in bepo*) echo "Français BÉPO";; "") echo "Français (AZERTY)";; *) echo "Français (AZERTY, $v)";; esac ;;
    be) echo "Belge (AZERTY)";; ch) [[ $v == fr* ]] && echo "Suisse romande (QWERTZ)" || echo "Suisse (QWERTZ)";;
    ca) echo "Canadien français";; us) echo "Anglais US (QWERTY)";; gb) echo "Anglais UK (QWERTY)";;
    de) echo "Allemand (QWERTZ)";; es) echo "Espagnol";; pt) echo "Portugais";; "") echo "non défini";;
    *) echo "$l${v:+ ($v)}";;
  esac
}
kbd_apply
while true; do
  KB=$(kbd_name)
  CH=$(whiptail --title "$T" --nocancel --default-item ok --menu \
"Clavier utilisé par ce serveur : $KB

C'est la disposition choisie pendant l'installation. Elle sert pour
les mots de passe qui vont être demandés : vérifiez qu'elle correspond
au clavier branché sur l'ordinateur (en France : AZERTY).

Test : tapez « azerty » ci-dessous avec l'option Tester." 19 $W 3 \
      ok "Le clavier est correct, continuer" \
      test "Tester le clavier" \
      change "Changer de disposition de clavier" 3>&1 1>&2 2>&3) || CH=ok
  case "$CH" in
    test) TXT=$(whiptail --title "$T" --inputbox "Tapez quelques lettres et chiffres (ex. : azerty 1234) :" 10 $W 3>&1 1>&2 2>&3) || true
          whiptail --title "$T" --msgbox "Vous avez tapé : ${TXT:-(rien)}\n\nSi le texte ne correspond pas aux touches pressées, choisissez « Changer de disposition »." 11 $W ;;
    change) clear; dpkg-reconfigure -f dialog keyboard-configuration </dev/tty1 >/dev/tty1 2>&1 || true
            kbd_apply
            # le nouveau choix est gardé pour tous les démarrages suivants
            systemctl enable -q mcie-clavier.service 2>/dev/null || true
            (update-initramfs -u >/dev/null 2>&1 &) ;;
    *) break ;;
  esac
done
# shellcheck disable=SC1090
[[ -f $CONF ]] && . "$CONF"
PLAYERS=${MCIE_PLAYERS:-8}
WORLD=${MCIE_WORLD:-Navezgane}
CROSSPLAY=${MCIE_CROSSPLAY:-0}

msg() { whiptail --title "$T" --msgbox "$1" "${2:-20}" $W; }

msg "Bienvenue !

Debian 13 est installé. Cet assistant va maintenant :

  1. vérifier la connexion Internet ;
  2. confirmer le cross-play, le nombre de joueurs et le monde ;
  3. vérifier la mémoire (RAM) et créer un fichier d'échange si besoin ;
  4. définir le mot de passe du panneau web ;
  5. installer SteamCMD et télécharger le serveur 7 Days to Die
     (de 10 à 40 minutes selon votre connexion).

Ne débranchez pas la machine pendant l'installation." 20

# --- Réseau : adresse fixe saisie à la main pendant l'installation (pas de DHCP)
net_iface() { ip -o -4 route show default 2>/dev/null | awk '{print $5; exit}'; }
net_iface_any() { local i; i=$(net_iface); [[ -n "$i" ]] && { echo "$i"; return; }
  ip -o link show 2>/dev/null | awk -F': ' '$2!="lo"{print $2; exit}' | cut -d@ -f1; }
net_show() {
  local i a g d
  i=$(net_iface_any); a=$(ip -o -4 addr show dev "$i" 2>/dev/null | awk '{print $4; exit}')
  g=$(ip -o -4 route show default 2>/dev/null | awk '{print $3; exit}')
  d=$(awk '/^nameserver/{printf "%s ", $2}' /etc/resolv.conf 2>/dev/null)
  printf 'Carte réseau : %s\nAdresse IP   : %s\nPasserelle   : %s\nDNS          : %s' "${i:-?}" "${a:-aucune}" "${g:-aucune}" "${d:-aucun}"
}
ip_ok() { [[ "$1" =~ ^([0-9]{1,3})\.([0-9]{1,3})\.([0-9]{1,3})\.([0-9]{1,3})$ ]] || return 1
  local o; for o in "${BASH_REMATCH[@]:1}"; do (( o <= 255 )) || return 1; done; }
net_edit() {
  local i a g d cidr ip pfx
  i=$(net_iface_any)
  a=$(ip -o -4 addr show dev "$i" 2>/dev/null | awk '{print $4; exit}')
  g=$(ip -o -4 route show default 2>/dev/null | awk '{print $3; exit}')
  d=$(awk '/^nameserver/{printf "%s ", $2}' /etc/resolv.conf 2>/dev/null); d=${d% }
  while true; do
    cidr=$(whiptail --title "$T" --inputbox "Adresse IP fixe du serveur, avec le masque en notation /xx\n(ex. : 192.168.0.20/24 pour le masque 255.255.255.0) :\n\nChoisissez une adresse hors de la plage DHCP de votre routeur." 13 $W "${a:-192.168.0.20/24}" 3>&1 1>&2 2>&3) || return 1
    ip=${cidr%/*}; pfx=${cidr#*/}; [[ "$cidr" == */* ]] || pfx=24
    if ip_ok "$ip" && [[ "$pfx" =~ ^[0-9]+$ ]] && (( pfx >= 8 && pfx <= 30 )); then break; fi
    msg "Adresse invalide. Exemple : 192.168.0.20/24" 8
  done
  while true; do
    g=$(whiptail --title "$T" --inputbox "Passerelle (adresse de votre box ou de votre routeur) :" 10 $W "${g:-192.168.0.254}" 3>&1 1>&2 2>&3) || return 1
    ip_ok "$g" && break; msg "Adresse de passerelle invalide." 8
  done
  while true; do
    d=$(whiptail --title "$T" --inputbox "Serveur(s) DNS, séparés par des espaces\n(ex. : l'adresse de la box, ou 1.1.1.1 9.9.9.9) :" 11 $W "${d:-$g 1.1.1.1}" 3>&1 1>&2 2>&3) || return 1
    local okd=1 x; for x in $d; do ip_ok "$x" || okd=0; done
    [[ -n "$d" && $okd == 1 ]] && break; msg "Adresse DNS invalide." 8
  done
  [[ -f /etc/network/interfaces ]] && cp -a /etc/network/interfaces "/etc/network/interfaces.mcie-$(date +%Y%m%d-%H%M%S)"
  cat > /etc/network/interfaces <<NETEOF
# Réseau configuré par l'assistant MCIE (adresse fixe)
source /etc/network/interfaces.d/*

auto lo
iface lo inet loopback

allow-hotplug $i
iface $i inet static
	address $ip/$pfx
	gateway $g
NETEOF
  : > /etc/resolv.conf; for x in $d; do echo "nameserver $x" >> /etc/resolv.conf; done
  ip addr flush dev "$i" 2>/dev/null; ifdown "$i" >/dev/null 2>&1; ifup "$i" >/dev/null 2>&1 || systemctl restart networking >/dev/null 2>&1
  sleep 2
  msg "Nouvelle configuration réseau :\n\n$(net_show)" 12
}
while true; do
  if whiptail --title "$T" --yes-button "C'est correct" --no-button "Modifier" --yesno \
"Configuration réseau saisie pendant l'installation (adresse fixe) :

$(net_show)

Le serveur garde toujours cette adresse : c'est elle qu'il faut utiliser
pour les redirections de ports de la box et du routeur." 17 $W; then
    break
  fi
  net_edit || true
done

until getent hosts deb.debian.org >/dev/null 2>&1 && getent hosts steamcdn-a.akamaihd.net >/dev/null 2>&1; do
  CH=$(whiptail --title "$T" --nocancel --menu "Pas de connexion Internet.\n\n$(net_show)\n\nVérifiez le câble, l'adresse IP, la passerelle et le DNS." 20 $W 3 \
      retry "Réessayer" \
      edit "Modifier la configuration réseau" \
      later "Plus tard (l'assistant se relancera au prochain démarrage)" 3>&1 1>&2 2>&3) || CH=retry
  case "$CH" in
    edit) net_edit || true ;;
    later) clear; echo "Relancez l'assistant à tout moment : sudo $SRC/iso/mcie-firstboot.sh"; exit 0 ;;
  esac
  sleep 3
done

RAMHAVE=$(awk '/MemTotal/{printf "%.1f", $2/1048576}' /proc/meminfo)
SWAPHAVE=$(awk '/SwapTotal/{printf "%.1f", $2/1048576}' /proc/meminfo)
while true; do
  DEFNO=(--defaultno); [[ $CROSSPLAY == 1 ]] && DEFNO=()
  if whiptail --title "$T" "${DEFNO[@]}" --yesno \
"Accueillir des joueurs PS5 et Xbox Series X|S (cross-play) ?

Conditions : 8 joueurs maximum, anti-triche actif, aucun mod,
monde de 8K maximum. Les joueurs PC Steam peuvent toujours se connecter.
PS4, Xbox One et Switch ne sont pas compatibles." 13 $W; then CROSSPLAY=1; else CROSSPLAY=0; fi
  MAXP=100; [[ $CROSSPLAY == 1 ]] && MAXP=8
  P=$(whiptail --title "$T" --inputbox "Nombre de joueurs connectés en même temps (1 à $MAXP) :\n\nChaque joueur consomme 200 à 400 Mo de RAM." 12 $W "$(( PLAYERS > MAXP ? MAXP : PLAYERS ))" 3>&1 1>&2 2>&3) || P=$PLAYERS
  if ! [[ "$P" =~ ^[0-9]+$ ]] || (( P < 1 || P > MAXP )); then msg "Nombre invalide (1 à $MAXP)." 8; continue; fi
  PLAYERS=$P
  ITEMS=(Navezgane "Navezgane, carte fixe 6K (4 Go)" RWG:6144 "Monde aléatoire 6K (4 Go)" RWG:8192 "Monde aléatoire 8K (5 Go)")
  [[ $CROSSPLAY == 1 ]] || ITEMS+=(RWG:10240 "Monde aléatoire 10K (6 Go)")
  [[ $CROSSPLAY == 1 && $WORLD == RWG:10240 ]] && WORLD=RWG:8192
  WORLD=$(whiptail --title "$T" --default-item "$WORLD" --menu "Monde du serveur (mémoire occupée par le monde chargé) :" 16 $W 4 "${ITEMS[@]}" 3>&1 1>&2 2>&3) || WORLD=Navezgane
  case "$WORLD" in Navezgane|RWG:6144) BASE=4 ;; RWG:8192) BASE=5 ;; *) BASE=6 ;; esac
  read -r RAMMIN RAMREC LEVEL < <(awk -v b="$BASE" -v p="$PLAYERS" -v h="$RAMHAVE" 'BEGIN{
    mn=b+p*0.2+1; rc=(b+p*0.4+1)*1.25; if(rc<8)rc=8;
    printf "%.1f %.1f %s\n", mn, rc, (h>=rc)?"ok":((h>=mn)?"juste":"bas") }')
  case $LEVEL in
    ok) V="✔ La mémoire de cette machine est suffisante." ;;
    juste) V="⚠ Suffisant pour lancer le jeu, mais sans marge." ;;
    *) V="✖ Mémoire insuffisante pour cette configuration." ;;
  esac
  if whiptail --title "$T" --yes-button "Continuer" --no-button "Modifier" --yesno \
"Besoins pour $PLAYERS joueurs, monde $WORLD

  Monde chargé .................... $BASE Go
  Joueurs ($PLAYERS × 200 à 400 Mo) ...... $(awk -v p="$PLAYERS" 'BEGIN{printf "%.1f à %.1f", p*0.2, p*0.4}') Go
  Debian 13 ....................... 1 Go

  MINIMUM pour lancer le jeu : $RAMMIN Go
  CONSEILLÉ (+25 %, 8 Go min): $RAMREC Go

  Cette machine : $RAMHAVE Go de RAM, swap $SWAPHAVE Go, $(nproc) cœur(s).
  $V

Cross-play PS5 / Xbox Series : $([[ $CROSSPLAY == 1 ]] && echo "activé" || echo "désactivé (PC Steam uniquement)")" 22 $W; then
    break
  fi
done

if [[ $LEVEL != ok ]] && awk -v s="$SWAPHAVE" 'BEGIN{exit !(s<2)}'; then
  SWAPSIZE=$(awk -v r="$RAMREC" -v h="$RAMHAVE" 'BEGIN{x=int(r-h+0.999); if(x<4)x=4; if(x>16)x=16; print x}')
  FREE=$(df -BG --output=avail / | tail -1 | tr -dc '0-9')
  if (( FREE > SWAPSIZE + 30 )) && whiptail --title "$T" --yesno \
      "La RAM est juste pour cette configuration.\n\nCréer un fichier d'échange (swap) de $SWAPSIZE Go ?\nIl évite les plantages pendant la lune de sang (au prix de ralentissements)." 12 $W; then
    if { fallocate -l "${SWAPSIZE}G" /swapfile && chmod 600 /swapfile && mkswap /swapfile && swapon /swapfile; } >>"$LOG" 2>&1; then
      grep -q '^/swapfile' /etc/fstab || echo '/swapfile none swap sw 0 0' >> /etc/fstab
      echo 'vm.swappiness=10' > /etc/sysctl.d/91-mcie-swap.conf
    else
      msg "Impossible de créer le fichier d'échange (voir $LOG). L'installation continue." 8
    fi
  fi
fi

while true; do
  PW1=$(whiptail --title "$T" --passwordbox "Mot de passe du panneau web (utilisateur « admin », 6 caractères minimum) :" 10 $W 3>&1 1>&2 2>&3) || continue
  PW2=$(whiptail --title "$T" --passwordbox "Confirmez le mot de passe :" 10 $W 3>&1 1>&2 2>&3) || continue
  [[ "$PW1" == "$PW2" && ${#PW1} -ge 6 ]] && break
  msg "Les mots de passe ne correspondent pas ou sont trop courts." 8
done

clear
echo -e "\e[1;31m  MCIE 7D2D Manager — installation du serveur 7 Days to Die\e[0m"
echo "  Journal complet : $LOG"
echo
XPFLAG=--no-crossplay; [[ $CROSSPLAY == 1 ]] && XPFLAG=--crossplay
if printf '%s\n' "$PW1" | "$SRC/install.sh" --with-game --players "$PLAYERS" --world "$WORLD" $XPFLAG --password-stdin --yes --start 2>&1 | tee -a "$LOG"; [[ ${PIPESTATUS[1]} -eq 0 ]]; then
  unset PW1 PW2
  IP=$(hostname -I | awk '{print $1}')
  TPW=$(sed -n 's/^TELNET_PASSWORD_INITIAL=//p' /etc/mcie-7d2d/telnet-password.txt 2>/dev/null)
  touch /etc/mcie-7d2d/firstboot.done
  systemctl disable mcie-firstboot.service >/dev/null 2>&1
  msg "Installation terminée !

Panneau web :  http://$IP:8090
Utilisateur :  admin  (mot de passe choisi à l'instant)
Mot de passe telnet (console d'administration) : ${TPW:-voir le panneau}

Le serveur démarre : 2 à 10 minutes, plus si un monde aléatoire
doit être généré.

À faire sur votre box : rediriger vers $IP les ports
  26900/TCP, 26900/UDP et 26901 à 26903/UDP.
Ne pas ouvrir 8090 (panneau) ni 8081 (telnet) sur Internet." 22
else
  unset PW1 PW2
  msg "L'installation n'a pas pu se terminer.

Consultez le journal : $LOG

Pour réessayer :
  - redémarrez la machine (l'assistant se relancera), ou
  - lancez : sudo $SRC/iso/mcie-firstboot.sh" 14
fi
clear
exit 0
