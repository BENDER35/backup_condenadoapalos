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