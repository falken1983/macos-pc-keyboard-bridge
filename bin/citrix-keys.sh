#!/bin/zsh

echo "Esperando a que inicies una sesión en Citrix Viewer..."

# 1. Esperar a que exista una ventana activa de Citrix Viewer (sin modificar nada aún)
while ! pgrep -x "Citrix Viewer" > /dev/null; do
  sleep 2
done

# 2. Activar perfil Windows/Excel solo cuando la sesión remota ya está abierta
hidutil property --set '{"UserKeyMapping":[
  {"HIDKeyboardModifierMappingSrc":0x7000000E3,"HIDKeyboardModifierMappingDst":0x7000000E2},
  {"HIDKeyboardModifierMappingSrc":0x7000000E2,"HIDKeyboardModifierMappingDst":0x7000000E3}
]}' > /dev/null

for id in 32 33 79 81; do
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
