#!/bin/zsh

echo "Esperando a que inicies una sesión en Citrix Viewer o UTM..."

# 1. Esperar hasta que exista una ventana activa de Citrix o UTM
while ! /usr/bin/pgrep -x "Citrix Viewer|UTM" > /dev/null; do
  sleep 2
done

# 2. Activar perfil teclado PC ISO completo (7 reglas):
#    - Fn/Globo (0xFF00000003) -> Left Control (0x7000000E0)   [Ctrl]
#    - Left Option (0xE2)      -> Left Command (0x7000000E3)   [Windows / Start]
#    - Left Command (0xE3)     -> Left Option (0x7000000E2)    [Alt]
#    - Right Command (0xE7)    -> Right Option (0x7000000E6)   [AltGr]
#    - Right Option (0xE6)     -> Right Control (0x7000000E4)  [Right Ctrl]
#    - ºª\ (0x64) <-> <> (0x35)                                [ISO ES]
/usr/bin/hidutil property --set '{"UserKeyMapping":[
  {"HIDKeyboardModifierMappingSrc":0xFF00000003,"HIDKeyboardModifierMappingDst":0x7000000E0},
  {"HIDKeyboardModifierMappingSrc":0x7000000E2,"HIDKeyboardModifierMappingDst":0x7000000E3},
  {"HIDKeyboardModifierMappingSrc":0x7000000E3,"HIDKeyboardModifierMappingDst":0x7000000E2},
  {"HIDKeyboardModifierMappingSrc":0x7000000E7,"HIDKeyboardModifierMappingDst":0x7000000E6},
  {"HIDKeyboardModifierMappingSrc":0x7000000E6,"HIDKeyboardModifierMappingDst":0x7000000E4},
  {"HIDKeyboardModifierMappingSrc":0x700000064,"HIDKeyboardModifierMappingDst":0x700000035},
  {"HIDKeyboardModifierMappingSrc":0x700000035,"HIDKeyboardModifierMappingDst":0x700000064}
]}' > /dev/null

# Liberar Mission Control (32), App Expose (33), Diccionario ^Cmd+D (70) y Spaces (79, 81)
for id in 32 33 70 79 81; do
  /usr/bin/defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add $id "<dict><key>enabled</key><false/></dict>"
done
/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u

echo "Sesión detectada: perfil teclado PC ISO activo."

# 3. Vigilar mientras Citrix o UTM sigan abiertos
while /usr/bin/pgrep -x "Citrix Viewer|UTM" > /dev/null; do
  sleep 2
done

# 4. Restaurar macOS al cerrar
"$HOME/bin/mac-keys.sh"
