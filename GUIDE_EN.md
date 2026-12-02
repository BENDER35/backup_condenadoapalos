# Didactic Guide for Windows Backup

## Introduction
This guide provides step-by-step instructions on how to use the `backup_windows_lan.sh`
script to perform backups of Windows machines on a local network. The script runs on a
Linux system and uses the SMB/CIFS protocol to access shared folders on Windows computers.

## Prerequisites

1. **Operating System**: Any Linux distribution with SMB support.
2. **Installed packages**:
   - `cifs-utils`: to mount Windows shared folders.
   - `rsync`: for file synchronization.
   - `ping`, `mount`, `umount` (usually included).
3. **Network access**: Windows computers must have file sharing enabled and the `C$`
   administrative share must be accessible from the network.
4. **Credentials**: You may need a username and password with read access to the Windows
   shares, or configure guest access if allowed.

## Installation

1. Clone or download this repository to your Linux machine:
   ```bash
   git clone https://github.com/your-user/backup_condenadoapalos.git
   cd backup_condenadoapalos
   ```
2. Make the script executable:
   ```bash
   chmod +x backup_windows_lan.sh
   ```
3. Verify that `cifs-utils` is installed:
   ```bash
   sudo apt-get install cifs-utils   # Debian/Ubuntu
   # or
   sudo yum install cifs-utils       # RHEL/CentOS
   ```

## Script Configuration

Open `backup_windows_lan.sh` in a text editor and modify the following variables
according to your environment:

| Variable | Description | Example Value |
|----------|-------------|----------------|
| `LAN_SUBNET` | IP range of the local network where the script will search for computers. | `192.168.1.0/24` |
| `BACKUP_DIR` | Local directory where backups will be stored. | `/home/user/backup_windows_lan` |
| `USERNAME` | Username to access Windows shares. | `Administrator` |
| `PASSWORD` | Password for the user. Leave empty for guest access. | `` |
| `SHARED_FOLDER` | Target shared folder on Windows computers. Usually `C$`. | `C$` |
| `TARGET_SUBFOLDER` | Subfolder inside `C:` to back up (e.g., `Users\Public`). Leave empty to back up the whole drive. | `Users\\Public` |

## Execution

Run the backup script with:

```bash
./backup_windows_lan.sh
```

### What happens during execution

1. The script pings each IP address in the configured range to check if the host is up.
2. For responding hosts, it attempts to mount the `//IP/C$` share using the CIFS filesystem.
3. `rsync` is run to copy files from the shared folder to the local backup directory,
   preserving permissions and deleting files that no longer exist on the source.
4. After finishing, the mounted share is automatically unmounted.
5. A log file is generated at `backup_lan.log` inside the backup directory.

### Checking the log

After execution, you can review the log file for details:

```bash
cat backup_lan.log
```

Look for lines indicating "Error", "Could not mount", or "Finished" to understand the
status of each computer.

## Troubleshooting

| Problem | Possible Cause | Solution |
|---------|----------------|----------|
| "Host unreachable" | The computer is turned off or outside the IP range. | Verify that the computer is on and on the same subnet. |
| "Could not mount share" | Incorrect credentials or share not available. | Check the username/password and that the `C$` share is properly shared. |
| "Permissions denied" | The user lacks read/write permission on the folder. | Adjust share permissions on the Windows computer. |
| Empty backup | `TARGET_SUBFOLDER` wrong folder or source folder empty. | Verify the subfolder path or leave empty to back up the entire `C:` drive. |

## Backup and Maintenance

- Run the script regularly (daily, weekly) using `cron` or your preferred scheduler.
- Periodically check that the `BACKUP_DIR` directory has enough disk space.
- Occasionally inspect the backup contents to ensure important files are present.

## License

This project is licensed under the MIT License. See the `LICENSE` file for more details.