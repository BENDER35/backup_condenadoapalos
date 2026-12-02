# Guía Didáctica p'Arripiscu de Segundu paEquipos Windows

## Introducción
Esta guía explica paso a paso como usar l'script `backup_windows_lan.sh` pa
realizar copi de segundu dels equipos Windows que están na rete local. L'script
se ejecuta en un sistema Linux y usa'l protocolo SMB/CIFS pa acceder a carpetas
compartíes d'equipos Windows.

## Requisitos prévios

1. **Sistema operativu**: Cualquier distribución Linux que supporte SMB.
2. **Paquetes instalados**:
   - `cifs-utils`: pa montar carpetas compartíes Windows.
   - `rsync`: pa sincronización d'arxivos.
   - `ping`, `mount`, `umount` (generalmente incluidos).
3. **Accesu de rede**: Los equipos Windows deben tener activada'l partedí de arquivios
   y'l carpetu `C$` (administratiu) debe ser accesible dalla rede.
4. **Credenciaes**: Pueden ser necesariu un nome d'usuariu y contrasenya con permisos
   de llectura nos equipos Windows, o configurar accesu si estí permitíu.

## Instalación

1. Clona o descarga esti repositoriu na tu máquina Linux:
   ```bash
   git clone https://github.com/tu-usuario/backup_condenadoapalos.git
   cd backup_condenadoapalos
   ```
2. Haz l'script executable:
   ```bash
   chmod +x backup_windows_lan.sh
   ```
3. Verifica que `cifs-utils` estíu instaláu:
   ```bash
   sudo apt-get install cifs-utils   # Debian/Ubuntu
   # o
   sudo yum install cifs-utils       # RHEL/CentOS
   ```

## Configuración del script

Abre `backup_windows_lan.sh` en un editor de textiles y modifica les siguintes
variables según'l ll'aciu dell'entorn:

| Variable | Descripción | Valor d'usu example |
|----------|-------------|---------------------|
| `LAN_SUBNET` | Rango d'IP de la rede local onde'l script va buscar equinos. | `192.168.1.0/24` |
| `BACKUP_DIR` | Directori local onde van ser llertados los respaldos. | `/home/usuario/backup_windows_lan` |
| `USERNAME` | Nome d'usuariu pa acceder a carpetes compartíes Windows. | `Administrator` |
| `PASSWORD` | Contrasenya del usuariu. Déjala vacía p'accesu invitáu. | `` |
| `SHARED_FOLDER` | Carpeta compartida yeut en equinos Windows. Generalmente `C$`. | `C$` |
| `TARGET_SUBFOLDER` | Subcarpeta dentró de `C:` pa respaldar (p. ej., `Users\Public`). Deixar vacíu p'arrespaldar tolu'l `C:`. | `Users\\Public` |

## Ejecución

Pa iniciar la copi de segundu, ejecuta:

```bash
./backup_windows_lan.sh
```

### Qu'había dientro dell'esecución

1. L'script fai un ping a cada dirección IP del rango configuráu pa comprobar si'l
   homen ta en lliña.
2. Pa los equipos que respuenden, intenta montar'l carpetu `//IP/C$` usant sistema
   de fitxeros CIFS.
3. Ya execútase `rsync` pa copiar arquivos de la carpeta compartida al directoriu local
   de respaldu, conservando permesos y borrando arquivos que dientro na fuente non existen.
4. Cuando remata, monte compartíu desmontar automáticamente.
5. Yá generase un fitxer de log `backup_lan.log` dentro del directoriu de respaldu.

### Revisar el log

Después dell'execución, puedes revisar'l fitxer de log pa ver details:

```bash
cat backup_lan.log
```

Busca línees que indiquen "Error", "No se pudo montar" o "Finalizado" pa entender
'l situation d'cada equipu.

## Solución de problemes

| Problema | Causa probable | Solución |
|----------|----------------|----------|
| "Host no alcanzable" | El equipu ta apagáu o fora del rángu d'IP. | Verify que'l equipu ta encendido y na mesma subret. |
| "No se pudo montar la compartida" | Credenciales incorrectes o compartida non disponible. | Comprueba'l nome d'usuariu/contrasenya y que'l carpetu `C$` esté compartíu. |
| "Permisos denegao" | L'usuari non tien permiso de llectura/escritura na carpeta. | Ajusta los permisos de compartición nel equipu Windows. |
| Respaldu vacío | `TARGET_SUBFOLDER` ruta incorrecta o carpeta vacía. | Verifica'l nome de la subcarpeta o deixala vacía pa respaldar tolu'l `C:`. |

## Respaldu y mantenimiento

- Ejecute'l script periódicamente (diariu, semanal) usant `cron` o el teu programador
  favoritu.
- Comproba de närcu la directoriu `BACKUP_DIR` tien suficiente espaciu en discu.
- De Cuando en cuando, inspecciona'l conteníu del respaldu pa segurar que arquivos
  importante ta presentes.

## Llicencia

Esti proyecto está polo llicencia MIT. Vé l'archivu `LICENSE` pa más detalhes.