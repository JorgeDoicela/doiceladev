> **Language / Idioma:** **English** | [Español](../../../es/compartido/laboratorios/vm-debian-ubuntu.md)

# Clean VM Preparation (Debian 12/13 & Ubuntu 24.04 LTS)

Shared guide for provisioning a reproducible, safe practice environment before running any hardening lab in this repository.

---

## 1. Why Use a VM with Snapshots Instead of a Container

Docker containers share the host kernel and do not natively run `systemd`, `sysctl`, `ufw`/`nftables`, `sshd`, `fail2ban`, or `AppArmor` like a full operating system. To practice Linux hardening faithfully, you need a real virtual machine (VirtualBox, VMware Workstation, KVM/Libvirt, or Proxmox) with direct console access in case you lock yourself out of the network or SSH.

---

## 2. Recommended Sizing

| Practice Profile | vCPU | RAM | Disk | Recommended ISO |
|---|---|---|---|---|
| **Linux Server (headless)** | 1–2 | 1–2 GB | 20 GB | Debian 12/13 netinst or Ubuntu 24.04 LTS Server |
| **Personal Machine (desktop)** | 2 | 2–4 GB | 30 GB | Debian 12/13 or Ubuntu 24.04 LTS Desktop |

**Recommended networking:**
* **Bridged Adapter:** the VM receives a LAN IP (e.g. `192.168.1.x`) so you can SSH into it from your workstation just like a remote server.
* **Alternative (NAT + Port Forwarding):** forward local port `2222` to port `22` on the VM if you prefer keeping it isolated from your LAN.

---

## 3. Initial Setup After OS Installation

Connect to the VM (console or SSH) and run this one-time baseline preparation before taking your snapshot:

```bash
# 1. Update package indexes and base system
sudo apt update && sudo apt upgrade -y

# 2. Install minimal operational tools for the labs
sudo apt install -y openssh-server sudo git curl

# 3. Verify SSH is running and check the VM IP address
sudo systemctl enable --now ssh
ip -brief addr
```

If you installed Debian and your user is not yet in the `sudo` group (run as `root` via `su -`):

```bash
usermod -aG sudo <your-user>
```

Log out and log back in for the `sudo` group membership to take effect.

---

## 4. Create the Baseline Snapshot (`00-clean-baseline`)

Before editing any security configuration (`ufw`, `sshd_config`, `sysctl`, `fail2ban`, `pam`):

1. Power off the VM cleanly (`sudo poweroff`) or leave it in a steady state.
2. In your hypervisor (VirtualBox, VMware, Proxmox, or Libvirt), create a snapshot named **`00-clean-baseline`**.
3. If any test locks you out of SSH or you want to repeat a lab from scratch, restore `00-clean-baseline` in seconds.

---

## 5. Clone the Repository Inside the VM

```bash
git clone https://github.com/JorgeDoicela/doiceladev.git
cd doiceladev
```

To run a specific lab (for example, Linux Firewall & UFW):

```bash
cd en/infrastructure/linux-firewall-ufw-netfilter-server-security
sudo ./scripts/diagnose.sh
```
