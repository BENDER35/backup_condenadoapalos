# Backup de Equipos Windows en Red Local

## Descripción general
Este repositorio contiene un script y documentación para realizar copias de seguridad
de los equipos Windows de una red local, respaldando sus carpetas compartidas (SMB/CIFS)
en un sistema Linux central.

### Características
- Escaneo de subred LAN para detectar equipos Windows.
- Intento de montaje automático de carpetas compartidas (`C$`).
- Sincronización de archivos con `rsync`, preservando permisos y eliminando archivos borrados.
- Registro detallado en `backup_lan.log`.
- Configurable para diferentes rangos de IP y credenciales.

### Estructura del repositorio
- `backup_windows_lan.sh`: Script principal de backup.
- `README.md`: Esta archivo, con descripción general.
- `GUIDE_ES.md`: Guía didáctica en español.
- `GUIDE_EN.md`: Didactic guide in English.
- `GUIDE_BA.md`: Didactic guide en bable (asturianu).

### Requisitos previos
- Sistema Linux con `cifs-utils` y `rsync` instalados.
- Acceso de red a las carpetas compartidas de los equipos Windows (generalmente `C$` admin$).
- Permisos de escritura en el directorio de backup especificado en el script.

### Uso
1. Edita `backup_windows_lan.sh` y ajusta las variables de configuración al inicio:
   - `LAN_SUBNET`: rango de IP de tu red local.
   - `BACKUP_DIR`: dónde se guardarán los backups.
   - `USERNAME` / `PASSWORD`: credenciales de acceso a las compartidas Windows (deja vacío para modo invitado).
2. Haz el script ejecutable: `chmod +x backup_windows_lan.sh`
3. Ejecuta: `./backup_windows_lan.sh`
4. Revisa el registro en `backup_lan.log`.

### Advertencias
- El script está diseñado para entornos donde los equipos Windows tienen compartida la carpeta `C$` y permiten acceso desde la red local.
- Realiza pruebas en un entorno controlado antes de usar en producción.
- Realiza copias de seguridad periódicas y verifica la integridad de los respaldos.


## Uso en Windows

- **WSL2 (recomendado):** `wsl --install`, después abre Ubuntu y ejecuta los scripts `.sh` como en Linux.
- **PowerShell nativo:** los scripts de espejo tienen versión `.ps1` en `scripts/`:

```powershell
$env:GITLAB_TOKEN = "tu-token-de-gitlab"
.\scripts\mirror-to-gitlab.ps1
$env:GH_TOKEN = "tu-token-de-github"
.\scripts\mirror-to-github.ps1
```

- Si el script principal solo existe en Bash, ejecútalo desde WSL o Git Bash.


## Uso en Android

- **Termux (recomendado):** instala Termux desde F-Droid y ejecuta `pkg update && pkg install git openssh`; después clona el repositorio con `git clone <url>`.
- **Scripts de espejo para Termux:** están en `scripts/` con el sufijo `.termux.sh`:

```bash
export GITLAB_TOKEN="tu-token-de-gitlab"
./scripts/mirror-to-gitlab.termux.sh
export GH_TOKEN="tu-token-de-github"
./scripts/mirror-to-github.termux.sh
```

- Los scripts `.sh` originales también funcionan en Termux. Si alguna herramienta requiere escritorio, usa `proot-distro install ubuntu`.


## Versión Windows (.NET)

El espejo también está implementado en C#/.NET 10 en `dotnet/MirrorNet`:

```powershell
cd dotnet\MirrorNet
dotnet publish -c Release -r win-x64 --self-contained false
$env:GITLAB_TOKEN = "tu-token-de-gitlab"
.\bin\Release\net10.0\win-x64\publish\MirrorNet.exe --to=gitlab
$env:GH_TOKEN = "tu-token-de-github"
.\bin\Release\net10.0\win-x64\publish\MirrorNet.exe --to=github
```

Los repositorios de destino ya vienen configurados en `mirror.json`; también puedes indicarlos con `--repo=owner/name.git`.

<!-- PLATAFORMAS:INICIO -->
## Plataformas: Windows · Android (APK) · Termux y espejo GitHub <-> GitLab

| Plataforma | Versión en este repo | Uso |
|---|---|---|
| Linux | Programa principal del repo (`backup_windows_lan.sh`) | Ejecuta el programa como indica el README principal |
| Windows | `windows/backup-condenadoapalos.cmd` / `windows/backup-condenadoapalos.ps1` | `powershell -ExecutionPolicy Bypass -File windows\backup-condenadoapalos.ps1 --list` · `windows\backup-condenadoapalos.cmd` |
| Android (APK) | `android/backup-condenadoapalos.apk` (WebView + puente a Termux) | Instala el APK y pulsa «Ejecutar en Termux» (requiere Termux de F-Droid) |
| Termux | `termux/backup-condenadoapalos.sh` | `bash termux/backup-condenadoapalos.sh --install` · `bash termux/backup-condenadoapalos.sh --list` · `bash termux/backup-condenadoapalos.sh --run 1` |

- **Espejo bidireccional automático:** GitHub: https://github.com/BENDER35/backup_condenadoapalos · GitLab: https://gitlab.com/BENDER_5000/backup_condenadoapalos
- GitLab → GitHub: *push mirror* nativo de GitLab (Settings → Repository → Mirroring) + respaldo `mirror-pull-gitlab.yml`.
- GitHub → GitLab: workflow `mirror-to-gitlab.yml` + `scripts/mirror.sh --to gitlab` (sin `--force`; si diverge, avisa).
- Verificar sin escribir: `bash scripts/mirror.sh --to gitlab --verify` y `bash scripts/mirror.sh --to github --verify`.
- Detalle completo y comandos de compilación: [`PLATAFORMAS.md`](PLATAFORMAS.md).
<!-- PLATAFORMAS:FIN -->

---

## Versión para Linux de bajos recursos / equipos antiguos (release aparte)

Se publica una release separada **`v2026.12.20-lowres`** pensada para equipos con pocos recursos o hardware antiguo.

### Artefactos (según el proyecto)
- `*-linux-portable.zip` / `.tar.gz`: paquete portable para Linux (scripts/JAR/binarios incluidos cuando aplica).
- `*_all.deb` / `*_amd64.deb`: paquete Debian/Ubuntu.
- `*-windows-x64.zip`: ejecutable/paquete para Windows x64 (cuando aplica).
- `*-linux-x64.zip`, `*-linux-arm64.zip`, `*-linux-armhf.zip`: binarios Linux (cuando aplica).
- `*.jar`: ejecutable Java (requiere JRE 8+), opción ligera para equipos antiguos.

### Recomendaciones para equipos antiguos / bajos recursos
- Preferir el binario/script/ JAR más simple (menor RAM/CPU).
- En Linux usar `.deb` o el paquete portable `.tar.gz`.
- Evitar modos con historial completo o ejecución paralela masiva; usar opciones de límite cuando existan.
- No requiere GPU ni servicios en segundo plano.
