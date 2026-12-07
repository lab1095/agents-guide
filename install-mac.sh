#!/usr/bin/env bash
# LAB1095 Agents: installs the Rakazo desktop app on macOS and points it at our server.
#   curl -fsSL https://agents.lab1095.dev/guide/install-mac.sh | bash
# Safe to run again:
#   1. Downloads the latest Rakazo .dmg, copies Rakazo.app to /Applications (skipped if already installed).
#   2. Writes ~/Library/Application Support/Rakazo/setup.json so the first launch opens our server instead of
#      Rakazo Cloud. It never replaces a setup.json that points elsewhere unless RAKAZO_OVERWRITE=1 (backup kept),
#      and never touches it while the app is running.
#   3. Opens the app. The Google login is yours.
set -euo pipefail

SERVER="https://agents.lab1095.dev"
URL="https://rakazo.com/api/download?platform=mac"
APP="/Applications/Rakazo.app"
CONF_DIR="$HOME/Library/Application Support/Rakazo"
SETUP="$CONF_DIR/setup.json"

say() { printf '%s\n' "$*"; }
die() { printf 'Erro: %s\n' "$*" >&2; exit 1; }

# Everything runs inside main, called on the last line: a download cut short never runs half a script.
main() {
[ "$(uname -s)" = "Darwin" ] || die "este script é para Mac."

running() { pgrep -x Rakazo >/dev/null 2>&1; }

if [ ! -d "$APP" ]; then
  work="$(mktemp -d)"; mnt="$work/mnt"; mkdir "$mnt"
  cleanup() { hdiutil detach "$mnt" -quiet 2>/dev/null || true; rm -rf "$work"; }
  trap cleanup EXIT
  say "Baixando o Rakazo (alguns minutos)..."
  curl -fsSL --retry 3 -o "$work/Rakazo.dmg" "$URL"
  hdiutil attach "$work/Rakazo.dmg" -nobrowse -readonly -mountpoint "$mnt" -quiet
  [ -d "$mnt/Rakazo.app" ] || die "não achei Rakazo.app dentro do instalador."
  cp -R "$mnt/Rakazo.app" /Applications/ 2>/dev/null || { say "Preciso da sua senha para copiar para /Applications."; sudo cp -R "$mnt/Rakazo.app" /Applications/; }
  say "Instalado em $APP"
else
  say "Rakazo já está em $APP. Mantendo (o app se atualiza sozinho)."
fi

write_setup() {
  mkdir -p "$CONF_DIR"
  ( umask 077; printf '{\n  "mode": "existing",\n  "serverUrl": "%s"\n}\n' "$SERVER" > "$SETUP.tmp" )
  mv "$SETUP.tmp" "$SETUP"
}
if running; then
  say "O Rakazo está aberto, então não mexi na escolha de servidor. Feche o app (Cmd+Q) e rode este script de novo."
elif [ ! -e "$SETUP" ]; then
  write_setup; say "Servidor pré-configurado: $SERVER"
elif grep "^  \"serverUrl\": *\"$SERVER/\?\"" "$SETUP" >/dev/null; then
  say "O servidor já estava configurado: $SERVER"
elif [ "${RAKAZO_OVERWRITE:-0}" = "1" ]; then
  cp "$SETUP" "$SETUP.bak.$(date +%Y%m%d%H%M%S)"; write_setup; say "Servidor trocado para $SERVER (cópia da configuração antiga guardada ao lado)."
else
  say "Já existe uma configuração de servidor diferente em $SETUP. Não alterei."
  say "Para usar o nosso: no Rakazo, menu 'Change Rakazo Server…', ou rode de novo com RAKAZO_OVERWRITE=1."
fi

open -a Rakazo || say "Abra o Rakazo pela pasta Aplicativos."
say "Pronto! Entre com o Google (@lab1095.com.br). Se aparecer o Rakazo Cloud, clique em 'Change server' no rodapé e use $SERVER"
}
main "$@"
