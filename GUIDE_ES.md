# Guía Didáctica de Copia de Seguridad para Equipos Windows

## Introducción
Esta guía explica paso a paso cómo utilizar el script `backup_windows_lan.sh` para
realizar copias de seguridad de los equipos Windows que están en tu red local.
El script se ejecuta en un sistema Linux y utiliza el protocolo SMB/CIFS para
acceder a las carpetas compartidas de los equipos Windows.

## Requisitos previos

1. **Sistema operativo**: Cualquier distribución Linux con soporte para SMB.
2. **Paquetes instalados**:
   - `cifs-utils`: para montar carpetas compartidas Windows.
   - `rsync`: para la sincronización de archivos.
   - `ping`, `mount`, `umount` (generalmente incluidos).
3. **Acceso de red**: Los equipos Windows deben tener activada la compartición de archivos
   y la carpeta `C$` (administrativa) debe ser accesible desde la red.
4. **Credenciales**: Necesitarás un nombre de usuario y contraseña con permisos de lectura
   en los equipos Windows, o configurar acceso invitado si está permitido.

## Instalación

1. Clona o descarga este repositorio en tu máquina Linux:
   ```bash
   git clone https://github.com/tu-usuario/backup_condenadoapalos.git
   cd backup_condenadoapalos
   ```
2. Haz el script ejecutable:
   ```bash
   chmod +x backup_windows_lan.sh
   ```
3. Verifica que `cifs-utils` esté instalado:
   ```bash
   sudo apt-get install cifs-utils   # Debian/Ubuntu
   # o
   sudo yum install cifs-utils       # RHEL/CentOS
   ```

## Configuración del script

Abre `backup_windows_lan.sh` en un editor de texto y modifica las siguientes variables
según tu entorno:

| Variable | Descripción | Valor ejemplo |
|----------|-------------|---------------|
| `LAN_SUBNET` | Rango de IP de la red local donde buscarán los equipos. | `192.168.1.0/24` |
| `BACKUP_DIR` | Directorio local donde se almacenarán los respaldos. | `/home/usuario/backup_windows_lan` |
| `USERNAME` | Nombre de usuario para acceder a las compartidas Windows. | `Administrator` |
| `PASSWORD` | Contraseña del usuario. Déjala vacía para modo invitado. | `` |
| `SHARED_FOLDER` | Carpeta compartida objetivo en los equipos Windows. Generalmente `C$`. | `C$` |
| `TARGET_SUBFOLDER` | Subcarpeta dentro de `C:` a respaldar (ej. `Users\Public`). | `Users\\Public` |

## Ejecución

Para iniciar la copia de seguridad, ejecuta:

```bash
./backup_windows_lan.sh
```

### Qué ocurre durante la ejecución

1. El script hace un ping simple a cada dirección IP del rango configurado.
2. Para los equipos respondientes, intenta montar la carpeta `//IP/C$` usando el
   sistema de archivos CIFS.
3. Se ejecuta `rsync` para copiar los archivos de la carpeta compartida al directorio
   de backup local, conservando permisos y eliminando archivos que ya no existen en la fuente.
4. Al finalizar, la carpeta montada se desmonta automáticamente.
5. Se genera un registro de log en `backup_lan.log` dentro del directorio de backup.

### Revisar el log

Después de la ejecución, puedes revisar el archivo de log para ver detalles:

```bash
cat backup_lan.log
```

Busca líneas que indiquen "Error", "No se pudo montar" o "Finalizado" para entender
el estado de cada equipo.

## Solución de problemas

| Problema | Posible causa | Solución |
|----------|---------------|----------|
| "Host no alcanzable" | El equipo está apagado o fuera de rango. | Verifica que el equipo esté encendido y en la misma subred. |
| "No se pudo montar la compartida" | Credenciales incorrectas o compartida no disponible. | Comprueba el nombre de usuario/contraseña y que la carpeta `C$` esté compartida. |
| "Permisos denegados" | El usuario no tiene permiso de lectura/escritura en la carpeta. | Ajusta los permisos de compartición en el equipo Windows. |
| Vacío en el respaldo | `TARGET_SUBFOLDER` incorrecto o carpeta vacía. | Verifica la ruta de la subcarpeta o dejala vacía para respaldar todo el `C:` |

## Respaldo y mantenimiento

- Ejecuta el script periódicamente (diario, semanal) usando `cron` o tu sistema de programador favorito.
- Realiza comprobaciones manuales de que el directorio `BACKUP_DIR` tenga suficiente espacio en disco.
- De vez en cuando, revisa el contenido del backup para asegurar que los archivos importantes están presentes.

## Licencia

Este proyecto está bajo la licencia MIT. Ver el archivo `LICENSE` para más detalles.