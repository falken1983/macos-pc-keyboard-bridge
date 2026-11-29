# macOS PC ISO Keyboard Bridge

Solución ligera y sin demonios residentes para emular un teclado **PC ISO Español** desde un MacBook (Apple Silicon) al conectarse a escritorios remotos **Windows 11 vía Citrix Workspace** (sin permisos de administrador en el invitado) o máquinas virtuales **Linux/Windows en UTM**, restaurando automáticamente la configuración nativa de macOS al cerrar la sesión.

---

## Características

* **Cero consumo residente en RAM/CPU:** Utiliza exclusivamente utilidades nativas de macOS (`hidutil`, `defaults`, `activateSettings` y `pgrep`).
* **Activación condicional automática:** El remapeo solo entra en vigor cuando detecta un proceso activo de `Citrix Viewer` o `UTM`, dejando intacto el comportamiento nativo de macOS y de entornos con mapeo propio (como *Try Omarchy*).
* **Disposición física PC ISO en la fila inferior:** Reordena `Fn` / `Control` / `Option` / `Command` a `Ctrl` / `Ctrl` / `Win (Super)` / `Alt`, además de corregir la inversión clásica entre `º ª \` y `< >`.
* **Liberación de atajos de sistema:** Desactiva temporalmente *Mission Control*, *App Exposé*, *Spaces* (`Ctrl + Flechas`) y el atajo oculto de diccionario (`^⌘D`, ID `70`) para permitir la navegación rápida en Excel (`Ctrl + Flechas`) y la gestión de escritorios virtuales en Windows 11 (`Win + Ctrl + D` y `Win + Ctrl + Flechas`).

---

## Mapa de teclas activo durante la sesión remota

| Tecla física (MacBook ISO ES) | Código HID origen | Tecla lógica enviada al invitado | Código HID destino | Función en Windows 11 / Linux |
| :--- | :--- | :--- | :--- | :--- |
| **`Fn` (🌐)** | `0xFF00000003` | `Left Control` | `0x7000000E0` | `Ctrl` (evita toques falsos en esquina) |
| **`Control (^)`** | `0x7000000E0` | `Left Control` *(sin cambio)* | `0x7000000E0` | `Ctrl` |
| **`Option (⌥)`** | `0x7000000E2` | `Left Command` | `0x7000000E3` | `Win` / `Super` |
| **`Command (⌘)`** | `0x7000000E3` | `Left Option` | `0x7000000E2` | `Alt` (`Alt + Tab` junto al espacio) |
| **`º ª \`** *(izq. del `1`)* | `0x700000064` | `< >` | `0x700000035` | `º ª \` en distribución PC ES |
| **`< >`** *(der. de `Shift` izq.)* | `0x700000035` | `º ª \` | `0x700000064` | `< >` en distribución PC ES |

### Atajos de Windows 11 resultantes

* **Cambiar entre ventanas (`Alt + Tab`):** `Command (⌘) + Tab`
* **Crear escritorio virtual (`Win + Ctrl + D`):** `Control` (o `Fn`) `+ Option (⌥) + D`
* **Moverse entre escritorios (`Win + Ctrl + Flechas`):** `Control` (o `Fn`) `+ Option (⌥) + Flecha Izq/Der`
* **Vista de tareas / Exposé (`Win + Tab`):** `Option (⌥) + Tab` *(requiere pantalla completa y permiso de Accesibilidad)*
* **Cerrar escritorio actual (`Win + Ctrl + F4`):** `Control` (o `Fn`) `+ Option (⌥) + F4`
* **Navegación de celdas en Excel:** `Control` (o `Fn`) `+ Flechas`

---

## Estructura del repositorio

```text
macos-pc-keyboard-bridge/
├── bin/
│   ├── citrix.sh                       # Vigilante de sesión remota y activador del perfil PC ISO
│   └── mac-keys.sh                     # Restauración inmediata del teclado y atajos nativos de macOS
├── shortcuts/
│   ├── Citrix-Windows.shortcut         # Atajo firmado para lanzar citrix.sh desde la barra de menús
│   └── Restaurar-Teclado-Mac.shortcut  # Atajo firmado de emergencia para lanzar mac-keys.sh
├── install.sh                          # Script de despliegue y configuración base en equipos nuevos
└── README.md
```

---

## Instalación en un equipo nuevo o restaurado

1. Clona el repositorio y ejecuta el instalador:

   ```bash
   git clone [https://github.com/](https://github.com/)<usuario>/macos-pc-keyboard-bridge.git
   cd macos-pc-keyboard-bridge
   chmod +x install.sh
   ./install.sh
   ```

2. El script `install.sh` realiza las siguientes acciones:
   * Copia `citrix.sh` y `mac-keys.sh` a `~/bin/` con permisos de ejecución.
   * Configura la tecla `Fn (🌐)` en **No hacer nada** (`AppleFnUsageType = 0`).
   * Activa las teclas de función estándar `F1`–`F12` (`fnState = true`).
   * Abre los asistentes de importación de ambos `.shortcut` en la app **Atajos** (fíjalos en la barra de menús para acceso rápido).
   * Abre el panel **Privacidad y seguridad → Accesibilidad**.

---

## Configuración manual requerida (una sola vez)

Por restricciones de seguridad de macOS (TCC) y preferencias de cliente, completa estos tres pasos tras ejecutar `install.sh`:

### 1. Permisos de Accesibilidad en macOS
En la ventana de **Ajustes del Sistema → Privacidad y seguridad → Accesibilidad** abierta por el instalador:
1. Pulsa **`+`**, presiona `Cmd + Shift + G` y añade **`Citrix Viewer.app`** desde una de estas rutas:
   * `/Library/Application Support/Citrix Receiver/Citrix Viewer.app`
   * `/Applications/Citrix Workspace.app/Contents/Helpers/Citrix Viewer.app`
2. Activa su interruptor en azul.

### 2. Modo Scancode en Citrix Workspace
1. Abre **Citrix Workspace → Ajustes (Preferences) → Teclado (Keyboard)**.
2. Cambia **Método de entrada** de *Unicode* a **Scancode**.
3. En **Enviar teclas especiales** (*Send Special Keys*), selecciona **Siempre** (*Always / Active HDX Session*).
4. Trabaja con la sesión remota en **Pantalla completa** nativa de macOS.

### 3. Reinicio de sesión de usuario (solo la primera vez)
`WindowServer` lee los cambios en `AppleSymbolicHotKeys` (incluyendo la desactivación del identificador oculto `70` para `^⌘D`) al iniciar la sesión gráfica. Cierra sesión en macOS (*Menú Apple → Cerrar sesión*) y vuelve a entrar para que `Control + Option + D` quede completamente libre.

---

## Uso diario y resolución de problemas

* **Inicio de jornada:** Ejecuta el atajo **Citrix Windows** desde la barra de menús antes o durante la apertura de tu escritorio remoto. El icono de engranaje permanecerá activo mientras exista una ventana de `Citrix Viewer` o `UTM`.
* **Fin de jornada:** Al cerrar `Citrix Viewer` o `UTM`, el script ejecuta automáticamente `~/bin/mac-keys.sh` y devuelve el teclado a su estado nativo.
* **Restauración manual de emergencia:** Si cierras el proceso abruptamente o necesitas recuperar el teclado macOS al instante, ejecuta el atajo **Restaurar Teclado Mac** o lanza en Terminal:

  ```bash
  ~/bin/mac-keys.sh
  ```

* **Distribución en invitados Linux (UTM):** Selecciona la distribución **Español estándar (`es`)** dentro del sistema invitado y evita *Español (Macintosh)* para no duplicar la inversión de `< >` y `º ª \`.