# KVM Manager

A modular Bash command-line utility for managing local KVM/libvirt virtual
machines. It provides a compact dashboard, an interactive menu, power and
snapshot operations, storage and network inspection, basic monitoring,
console/SSH access, cloning, and file-based backups.

> **Warning**
> Some commands are destructive. `destroy` force-stops a guest, `delete`
> permanently removes a guest and its storage, and snapshot reverts discard
> changes made after the selected snapshot. Read each confirmation prompt
> carefully.

## Features

- Display all or only running guests in a terminal dashboard
- Show guest state, vCPU count, sampled CPU usage, memory usage, and IP address
- Start, gracefully shut down, reboot, force-stop, or delete guests
- List, create, revert, and delete snapshots
- Inspect guest storage, network interfaces, and runtime statistics
- Open a serial console or SSH session
- Clone guests with `virt-clone`
- Back up domain XML and local disk image files
- Record actions in daily log files

## Requirements

- Linux with KVM and libvirt configured
- Bash 4 or later
- `virsh` (normally provided by `libvirt-client` or `libvirt-clients`)
- Permission to connect to the selected libvirt daemon
- Optional commands:
  - `virt-clone` for cloning
  - `virt-install` for the VM creation example
  - `ssh` and a discoverable guest IP for SSH access
- QEMU guest agent inside guests is recommended for OS, IP, and memory details

Example package installation:

```bash
# RHEL, Rocky Linux, AlmaLinux, or Fedora
sudo dnf install libvirt-client virt-install virt-clone openssh-clients

# Debian or Ubuntu
sudo apt install libvirt-clients virtinst openssh-client
```

Package names can vary by distribution and release.

## Installation

```bash
git clone https://github.com/naveenkumar-alla/kvm-manager.git
cd kvm-manager
chmod +x kvm-manager.sh
./kvm-manager.sh --help
```

If your user cannot access the system libvirt daemon, add the user to the
appropriate libvirt group and sign in again, or run the tool with suitable
privileges. You can explicitly choose a connection URI:

```bash
export LIBVIRT_DEFAULT_URI=qemu:///system
./kvm-manager.sh list --all
```

## Usage

```text
./kvm-manager.sh dashboard
./kvm-manager.sh menu
./kvm-manager.sh list [--all|--running]
./kvm-manager.sh info <vm>
./kvm-manager.sh start|shutdown|reboot|destroy|delete <vm>
./kvm-manager.sh snapshot list|create|revert|delete <vm> [snapshot]
./kvm-manager.sh storage <vm>
./kvm-manager.sh network <vm>
./kvm-manager.sh backup <vm>
./kvm-manager.sh clone <source_vm> <new_vm>
./kvm-manager.sh create
./kvm-manager.sh monitor [vm]
./kvm-manager.sh console <vm>
./kvm-manager.sh ssh <vm>
```

Examples:

```bash
./kvm-manager.sh list --running
./kvm-manager.sh info ubuntu01
./kvm-manager.sh snapshot create ubuntu01 before-upgrade
./kvm-manager.sh backup ubuntu01
./kvm-manager.sh clone ubuntu01 ubuntu01-test
./kvm-manager.sh ssh ubuntu01
```

Run `./kvm-manager.sh menu` for the interactive guest dashboard.

## Configuration

Edit `config.conf`:

```bash
LOG_DIR="./logs"
BACKUP_DIR="./backups"
SNAPSHOT_PREFIX="snap"
FILTER_RUNNING_ONLY=false
```

Relative log and backup paths are resolved from the project directory. Set
`FILTER_RUNNING_ONLY=true` to make the dashboard show only running guests by
default. Configure the libvirt connection with `LIBVIRT_DEFAULT_URI` in the
environment rather than storing it in this file.

## Backup behavior

The backup command creates a timestamped directory containing:

- the guest's libvirt XML definition;
- a block-device inventory; and
- copies of local regular-file disk images.

The command skips block devices that are not regular local files, such as LVM
volumes, network disks, and some storage-pool sources.

The current backup is a file copy, not an application-consistent backup.
Shut down the guest first, or use a filesystem/database-aware quiescing method,
when consistency matters. Keep the backup directory on storage with enough free
space and test restoration separately.

## Project structure

```text
kvm-manager.sh     Main command dispatcher
config.conf        Runtime configuration
lib/               Command modules and shared functions
backups/           Generated backups (ignored by Git)
logs/              Generated daily logs (ignored by Git)
```

## Troubleshooting

### Cannot connect to libvirt

Verify that libvirt is running and that the current user can access it:

```bash
virsh -c qemu:///system list --all
```

### Guest IP or OS shows as unavailable

Install and start the QEMU guest agent inside the VM. IP discovery may also
fall back to libvirt DHCP lease information.

### Console appears blank

The guest must have a serial console configured. Press `Ctrl+]` to leave a
`virsh console` session.

### CPU or memory values show `N/A`

These values depend on the guest state, libvirt statistics, the balloon driver,
and guest-agent availability.

## Security notes

- Review the code before running it with elevated privileges.
- Do not commit generated logs or backups; they may contain hostnames, IPs, XML
  definitions, or guest data.
- SSH uses your normal SSH configuration and host-key verification behavior.
- Keep destructive-operation confirmations enabled.

## Contributing

Issues and pull requests are welcome. Before submitting a change, run:

```bash
bash -n kvm-manager.sh lib/*.sh
shellcheck kvm-manager.sh lib/*.sh
```

## License

No license has been selected yet. Add a `LICENSE` file before accepting outside
contributions or redistributing the project, and update this section with the
chosen license.
