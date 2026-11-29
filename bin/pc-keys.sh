#!/bin/zsh

echo "Esperando a que inicies una sesión en Citrix Viewer..."

# 1. Esperar a que exista una ventana activa de Citrix Viewer (sin modificar nada aún)
while ! pgrep -x "Citrix Viewer" > /dev/null; do
  sleep 2
done

# 2. Activar perfil Windows/Excel:
#    - Fn/Globo (0xFF00000003) -> Left Control (0x7000000E0)
#    - Left Command (0xE3) <-> Left Option (0xE2)
#    - ºª\ (0x64) <-> <> (0x35)
hidutil property --set '{"UserKeyMapping":[
  {"HIDKeyboardModifierMappingSrc":0xFF00000003,"HIDKeyboardModifierMappingDst":0x7000000E0},
  {"HIDKeyboardModifierMappingSrc":0x7000000E3,"HIDKeyboardModifierMappingDst":0x7000000E2},
  {"HIDKeyboardModifierMappingSrc":0x7000000E2,"HIDKeyboardModifierMappingDst":0x7000000E3},
  {"HIDKeyboardModifierMappingSrc":0x700000064,"HIDKeyboardModifierMappingDst":0x700000035},
  {"HIDKeyboardModifierMappingSrc":0x700000035,"HIDKeyboardModifierMappingDst":0x700000064}
]}' > /dev/null

# Desactivar Mission Control (32), App Expose (33), Diccionario ^Cmd+D (70) y Spaces (79, 81)
for id in 32 33 70 79 81; do
  defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add $id "<dict><key>enabled</key><false/></dict>"
done
/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u

echo "Sesión detectada: teclado Windows/Excel activo."

# 3. Vigilar mientras la sesión siga abierta
while pgrep -x "Citrix Viewer" > /dev/null; do
  sleep 2
done

# 4. Restaurar macOS al cerrar la ventana remota
~/bin/mac-keys.sh
