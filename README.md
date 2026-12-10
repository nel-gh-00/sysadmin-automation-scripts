# Sysadmin Automation Scripts

Scripts de automatización orientados a producción para la administración de sistemas Linux y Windows Server, gestión de copias de seguridad, aprovisionamiento de usuarios y configuración de servicios de red.

## Scripts Incluidos

### Automatización en Linux (Bash)
1. **`linux-incremental-backup.sh`**: Gestor automatizado de copias de seguridad incrementales diarias mediante `cpio.bz2`, control de niveles y transferencia segura SFTP con verificación de integridad remota.
2. **`backup-helpers.sh`**: Librería auxiliar que centraliza el formato de fechas, validación de integridad bzip2 y transporte remoto SSH/SFTP.
3. **`linux-user-provisioning.sh`**: Utilidad de aprovisionamiento masivo de usuarios que lee ficheros de configuración y asigna UIDs seguros dentro de los rangos de política del sistema (`login.defs`).

### Automatización en Windows (PowerShell)
4. **`windows-service-management.ps1`**: Utilidad PowerShell para auditoría de servicios activos, filtrado por tipos de inicio y gestión del ciclo de vida de servicios del sistema.
5. **`windows-dhcp-scope-config.ps1`**: Script automatizado para la gestión de servidores DHCP en Windows Server, configurando ámbitos, puertas de enlace, DNS, rangos de exclusión, reservas estáticas y filtros de seguridad MAC.

## Pautas de Uso

- **Scripts de Linux**: Asegurar permisos de ejecución (`chmod +x *.sh`) y configurar autenticación basada en claves SSH para las transferencias de backups.
- **Scripts de PowerShell**: Ejecutar con privilegios de Administrador en PowerShell 5.1+ o PowerShell Core.
