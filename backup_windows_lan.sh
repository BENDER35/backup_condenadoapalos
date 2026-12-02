#!/bin/bash
# ==============================================================================
# Script de copia de seguridad para equipos Windows en una red local
# Realiza backup de carpetas compartidas (SMB/CIFS) de varios equipos Windows
# y las almacena en una ubicación central en este sistema Linux.
#
# Requisitos:
#   - cifs-utils instalado (mount -t cifs)
#   - acceso de lectura/escritura a las carpetas compartidas de los equipos Windows
#   - permisos adecuados en el directorio de backup
#
# PRECAUCIÓN: Este script intenta montar las carpetas administrativas admin$ (C:)
# y usuarios. Ajusta las variables de configuración según tu entorno.
# ==============================================================================

set -euo pipefail

# --- Configuración ---
# Rango de IP a escanear (ejemplo: 192.168.1.0/24). Se usan los últimos octeto
# varíables para iterar.
LAN_SUBNET="192.168.1.0/24"

# Directorio donde se guardarán los backups locales (debe existir y tener espacio).
BACKUP_DIR="/home/user/backup_windows_lan"
# Nombre de la carpeta compartida objetivo en los equipos Windows.
# Los equipos Windows suelen compartir admin$ (C:) y C$.
SHARED_FOLDER="C$"
# Carpeta dentro del C: a respaldar (ejemplo: "Users\Public" o raiz "")
TARGET_SUBFOLDER="Users\\Public"

# Credenciales de acceso a las compartidas Windows (dejar vacío para pedir al usuario).
# Si el equipo permite acceso sin contraseña, dejar USERNAME y PASSWORD vacíos.
USERNAME="Administrator"
PASSWORD=""

# Opciones de montaje CIFS (generalmente no es necesario modificarlas).
CIFS_OPTS="rw,uid=$(id -u),gid=$(id -g),file_mode=0664,dir_mode=0775,backupprefix=/backup"

# Fichero de log.
LOG_FILE="${BACKUP_DIR}/backup_lan.log"

# Crear directorio de backup si no existe
mkdir -p "${BACKUP_DIR}"
mkdir -p "$(dirname "${LOG_FILE}")"

# Función para registrar mensajes
log() {
    local msg="$1"
    echo "$(date '+%Y-%m-%d %H:%M:%S') - ${msg}" | tee -a "${LOG_FILE}"
}

# Función para intentar montar y respaldar un equipo
backup_host() {
    local ip="$1"
    local hostname
    hostname=$(getent hosts "${ip}" | awk '{print $1}' || echo "unknown-${ip}")
    log "Procesando equipo: ${hostname} (${ip})"

    # Verificar que el host esté alive (ping simple, un solo paquete)
    if ! ping -c 1 -W 1 "${ip}" > /dev/null 2>&1; then
        log "  -> Host no alcanzable, se omite."
        return 0
    fi

    # Intentar montar la carpeta compartida
    local mount_point="${BACKUP_DIR}/tmp_${ip}"
    mkdir -p "${mount_point}"

    local mount_cmd="mount -t cifs //${ip}/${SHARED_FOLDER} ${mount_point}"
    if [ -n "${PASSWORD}" ]; then
        mount_cmd="${mount_cmd} -o username=${USERNAME},password=${PASSWORD},${CIFS_OPTS}"
    else
        mount_cmd="${mount_cmd} -o guest,${CIFS_OPTS}"
    fi

    log "  -> Intentando montar //${ip}/${SHARED_FOLDER}..."
    if ! mount -t cifs "//${ip}/${SHARED_FOLDER}" "${mount_point}" \
        -o "username=${USERNAME},password=${PASSWORD},rw,uid=$(id -u),gid=$(id -g),file_mode=0664,dir_mode=0775" 2>/dev/null; then
        log "  -> No se pudo montar la compartida (posiblemente sin permisos o sin compartir)."
        rm -rf "${mount_point}"
        return 1
    fi

    # Determinar la carpeta fuente a respaldar
    local src_path
    if [ -n "${TARGET_SUBFOLDER}" ]; then
        # Windows usa backslash; rsync puede manejarlo
        src_path="//${ip}/${SHARED_FOLDER}/${TARGET_SUBFOLDER}"
    else
        src_path="//${ip}/${SHARED_FOLDER}"
    fi

    local dest_path="${mount_point}"

    # Ejecutar rsync para copiar archivos
    log "  -> Iniciando rsync de ${src_path} -> ${dest_path}"
    rsync -a --delete "${src_path}/" "${dest_path}/" 2>&1 | while IFS= read -r line; do
        log "  rsync: ${line}"
    done

    # Desmontar
    umount "${mount_point}" 2>/dev/null || true
    rm -rf "${mount_point}"

    log "  -> Finalizado equipo ${hostname}."
    return 0
}

# Función principal: iterar sobre IPs del subnet
# Para simplicidad, extraemos IPs del subnet usando un bucle simple.
# Nota: en entornos grandes, se recomienda usar herramientas como nmap o arp-scan.
log "=== Inicio de copia de seguridad de red LAN ==="
log "Subred configurada: ${LAN_SUBNET}"
log "Directorio de destino: ${BACKUP_DIR}"

# Generar lista de IPs desde el rango CIDR (solo .1 al .254)
# Esto es un workaround simple; para subnets reales se puede usar python o arp-scan.
for octet in $(seq 1 254); do
    ip=$(echo "${LAN_SUBNET}" | sed "s/\.0$/.${octet}/")
    backup_host "${ip}" &
    # Pequeña pausa para no saturar la red
    sleep 0.2
done
wait

log "=== Copia de seguridad finalizada ==="
exit 0