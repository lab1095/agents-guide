#!/usr/bin/env bash
# LAB1095 Agents: installs the Rakazo desktop app on Linux and points it at our server.
#   curl -fsSL https://agents.lab1095.dev/guide/install-linux.sh | bash
# What it does (safe to run again):
#   1. Debian/Ubuntu only: installs libfuse2 (needed by AppImages) with sudo, only if missing.
#   2. Downloads the latest Rakazo AppImage to ~/Applications/Rakazo.AppImage (skipped if already there).
#   3. Adds a menu entry (~/.local/share/applications/rakazo.desktop) and an icon.
#   4. Writes ~/.config/Rakazo/setup.json so the first launch opens our server instead of Rakazo Cloud.
#      It never replaces a setup.json that points elsewhere unless you run with RAKAZO_OVERWRITE=1 (backup kept),
#      and it never touches it while the app is running.
# It never signs in for you: the Google login is yours.
set -euo pipefail

SERVER="https://agents.lab1095.dev"
URL="https://rakazo.com/api/download?platform=linux"
APP_DIR="$HOME/Applications"
APP="$APP_DIR/Rakazo.AppImage"
ICON="${XDG_DATA_HOME:-$HOME/.local/share}/icons/hicolor/512x512/apps/rakazo.png"
DESKTOP="${XDG_DATA_HOME:-$HOME/.local/share}/applications/rakazo.desktop"
CONF_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/Rakazo"
SETUP="$CONF_DIR/setup.json"

say() { printf '%s\n' "$*"; }
die() { printf 'Erro: %s\n' "$*" >&2; exit 1; }

# Everything runs inside main, called on the last line: a download cut short never runs half a script.
main() {

[ "$(uname -s)" = "Linux" ] || die "este script é para Linux. No Mac use install-mac.sh; no Windows, install-windows.ps1."
case "$(uname -m)" in x86_64|amd64) ;; *) die "o Rakazo para Linux só existe para PCs x86_64; este é $(uname -m).";; esac
command -v curl >/dev/null || die "preciso do curl. No Ubuntu: sudo apt install curl"

# 1. libfuse2 (AppImages need it to start)
if ! { ldconfig -p 2>/dev/null || /sbin/ldconfig -p 2>/dev/null; } | grep 'libfuse\.so\.2' >/dev/null; then
  if command -v apt-get >/dev/null; then
    pkg=libfuse2
    apt-cache show libfuse2t64 >/dev/null 2>&1 && pkg=libfuse2t64
    say "O Rakazo vem num arquivo .AppImage, que precisa da biblioteca $pkg para abrir."
    if sudo -n true 2>/dev/null || { (: </dev/tty) 2>/dev/null && sudo -v; }; then
      say "Vou usar o sudo só para instalar esse pacote."
      if ! { sudo apt-get update -qq && sudo apt-get install -y "$pkg"; }; then
        say "Não consegui instalar $pkg. Rode no Terminal: sudo apt-get install -y $pkg"; NEED_FUSE=1
      fi
    else
      say "Não consegui usar o sudo aqui (sem terminal ou sem permissão). Depois, rode você mesmo no Terminal:"
      say "  sudo apt-get update && sudo apt-get install -y $pkg"
      NEED_FUSE=1
    fi
  else
    say "Aviso: não achei a biblioteca libfuse2 e este sistema não usa apt."
    say "Instale o pacote 'fuse2' (Arch: fuse2, Fedora: fuse-libs) com o gerenciador da sua distribuição e rode este script de novo."
  fi
fi

# 2. AppImage
mkdir -p "$APP_DIR"
if [ ! -f "$APP" ]; then
  say "Baixando o Rakazo (alguns minutos)..."
  tmp="$(mktemp "$APP_DIR/.Rakazo.XXXXXX")"
  trap 'rm -f "$tmp"' EXIT
  curl -fsSL --retry 3 -o "$tmp" "$URL"
  [ "$(head -c 4 "$tmp" | tail -c 3)" = "ELF" ] || die "o arquivo baixado não parece um programa. Tente de novo."
  chmod +x "$tmp"
  mv "$tmp" "$APP"
  trap - EXIT
else
  say "Rakazo já está em $APP. Mantendo (o app se atualiza sozinho)."
fi
chmod +x "$APP"

# 3. Icon and menu entry
if [ ! -f "$ICON" ]; then
  work="$(mktemp -d)"
  ( cd "$work" && APPIMAGE_EXTRACT_AND_RUN=1 "$APP" --appimage-extract 'usr/share/icons/*' >/dev/null 2>&1 || true
    png="$(find squashfs-root -name '*.png' 2>/dev/null | sort -V | tail -n1 || true)"
    if [ -n "$png" ]; then mkdir -p "$(dirname "$ICON")"; cp -L "$png" "$ICON" 2>/dev/null || true; fi ) || true
  rm -rf "$work"
fi
mkdir -p "$(dirname "$DESKTOP")"
cat > "$DESKTOP" <<DESK
[Desktop Entry]
Type=Application
Name=Rakazo
Comment=LAB1095 Agents
Exec="$APP" %U
Icon=$( [ -f "$ICON" ] && echo "$ICON" || echo application-x-executable )
Terminal=false
Categories=Network;Office;
StartupWMClass=Rakazo
MimeType=x-scheme-handler/rakazo;
DESK
command -v update-desktop-database >/dev/null && update-desktop-database "$(dirname "$DESKTOP")" 2>/dev/null || true

# 4. Pre-set the server (before the first launch)
write_setup() {
  mkdir -p "$CONF_DIR"
  ( umask 077; printf '{\n  "mode": "existing",\n  "serverUrl": "%s"\n}\n' "$SERVER" > "$SETUP.tmp" )
  mv "$SETUP.tmp" "$SETUP"
}
if pgrep -f 'Rakazo\.AppImage|/rakazo$' >/dev/null 2>&1; then
  say "O Rakazo está aberto, então não mexi na escolha de servidor. Feche o app e rode este script de novo."
elif [ ! -e "$SETUP" ]; then
  write_setup; say "Servidor pré-configurado: $SERVER"
elif grep "^  \"serverUrl\": *\"$SERVER/\?\"" "$SETUP" >/dev/null; then
  say "O servidor já estava configurado: $SERVER"
elif [ "${RAKAZO_OVERWRITE:-0}" = "1" ]; then
  cp "$SETUP" "$SETUP.bak.$(date +%Y%m%d%H%M%S)"; write_setup; say "Servidor trocado para $SERVER (cópia da configuração antiga guardada ao lado)."
else
  say "Já existe uma configuração de servidor diferente em $SETUP. Não alterei."
  say "Para usar o nosso: abra o Rakazo e escolha 'Change Rakazo Server…' no menu, ou rode de novo com RAKAZO_OVERWRITE=1."
fi

say ""
[ "${NEED_FUSE:-0}" = 1 ] && say "ANTES de abrir: instale a biblioteca com o comando sudo acima."
say "Pronto! Abra o Rakazo pelo menu de aplicativos."
say "Na primeira tela, entre com o Google (@lab1095.com.br). Se aparecer o Rakazo Cloud, clique em 'Change server' no rodapé e use $SERVER"
}
main "$@"
