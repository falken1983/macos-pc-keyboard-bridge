#!/bin/zsh
hidutil property --set '{"UserKeyMapping":[]}' > /dev/null
for id in 32 33 70 79 81; do
  defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add $id "<dict><key>enabled</key><true/></dict>"
done
/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
echo "Teclado nativo de macOS restaurado."
