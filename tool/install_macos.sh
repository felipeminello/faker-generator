#!/usr/bin/env bash
# Builda o Fake Generator para macOS (release) e instala em /Applications.
#
# Uso:
#   tool/install_macos.sh [--no-build] [--open] [--dest /Applications]
#
# Opções:
#   --no-build   só copia o .app que já está em build/, sem rodar o flutter build
#   --open       abre o app depois de instalar
#   --dest DIR   pasta de destino (padrão /Applications)
#
# O build sai assinado com Apple Development, só para uso nesta máquina. Para
# distribuir para outros Macs use tool/notarize.sh.

set -euo pipefail

cd "$(dirname "$0")/.."

name="Fake Generator"
app="build/macos/Build/Products/Release/$name.app"
dest=/Applications
build=1
open_after=0

while [[ $# -gt 0 ]]; do
  case $1 in
    --no-build) build=0; shift ;;
    --open) open_after=1; shift ;;
    --dest) dest=${2:?--dest precisa de um caminho}; shift 2 ;;
    -h | --help) sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "Opção desconhecida: $1" >&2; exit 1 ;;
  esac
done

[[ $(uname) == Darwin ]] || { echo "Este script só roda no macOS." >&2; exit 1; }

if [[ $build -eq 1 ]]; then
  flutter pub get
  flutter build macos --release
fi

[[ -d $app ]] || { echo "App não encontrado: $app (rode sem --no-build)" >&2; exit 1; }
[[ -d $dest ]] || { echo "Pasta de destino não existe: $dest" >&2; exit 1; }

target="$dest/$name.app"

# Fecha o app se estiver aberto, para poder substituí-lo.
if pgrep -x "$name" >/dev/null 2>&1; then
  echo "Fechando $name..."
  osascript -e "tell application \"$name\" to quit" >/dev/null 2>&1 || true
  sleep 1
fi

# Remove a instalação anterior (e o nome antigo, "Massa de Teste", se existir).
for old in "$target" "$dest/Massa de Teste.app"; do
  if [[ -d $old ]]; then
    echo "Removendo $old"
    rm -rf "$old" 2>/dev/null || sudo rm -rf "$old"
  fi
done

echo "Copiando para $target"
# ditto preserva assinatura, symlinks e atributos do bundle melhor que cp -R.
ditto "$app" "$target" 2>/dev/null || sudo ditto "$app" "$target"

# Build local não tem quarentena, mas garante que não haja uma herdada.
xattr -dr com.apple.quarantine "$target" 2>/dev/null || true

echo "Instalado: $target"

if [[ $open_after -eq 1 ]]; then
  open "$target"
fi
