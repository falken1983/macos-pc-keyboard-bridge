#!/bin/zsh
set -e

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"

# 1. Instalar los scripts de mapeo HID y restauración en ~/bin
mkdir -p "$HOME/bin"
cp "$REPO_DIR/bin/pc-keys.sh" "$HOME/bin/pc-keys.sh"
cp "$REPO_DIR/bin/mac-keys.sh" "$HOME/bin/mac-keys.sh"
chmod +x "$HOME/bin/pc-keys.sh" "$HOME/bin/mac-keys.sh"

# 2. Configurar preferencias base del teclado en macOS
#    - Tecla Fn/Globo (🌐) -> No hacer nada (0)
#    - Teclas F1-F12 como teclas de función estándar (true)
defaults write com.apple.HIToolbox AppleFnUsageType -int "0"
defaults write -g com.apple.keyboard.fnState -bool true

# 3. Importar los archivos .shortcut en la app Atajos
open "$REPO_DIR/macos_shortcuts/pc-keys-Windows.shortcut"
open "$REPO_DIR/macos_shortcuts/Restaurar-Teclado-Mac.shortcut"

# 4. Abrir el panel de Accesibilidad para autorizar pc-keys Viewer manualmente
open "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"

echo "Despliegue completado. Confirma la importación en Atajos y marca pc-keys Viewer en Accesibilidad."
