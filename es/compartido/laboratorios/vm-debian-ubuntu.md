> **Idioma / Language:** [English](../../../en/shared/labs/vm-debian-ubuntu.md) | **Español**

# Preparación de VM Limpia (Debian 12/13 y Ubuntu 24.04 LTS)

Guía transversal para montar un entorno de prácticas reproducible y seguro antes de ejecutar cualquiera de los laboratorios de hardening del repositorio.

---

## 1. Por qué usar una VM con Snapshot y no un Contenedor

Los contenedores Docker comparten el kernel del sistema anfitrión y no ejecutan de forma nativa `systemd`, `sysctl`, `ufw`/`nftables`, `sshd`, `fail2ban` ni `AppArmor` como un sistema operativo completo. Para practicar hardening de Linux de forma fiel se requiere una máquina virtual real (en VirtualBox, VMware Workstation, KVM/Libvirt o Proxmox) con acceso a consola directa en caso de bloqueo de red o SSH.

---

## 2. Dimensionamiento Recomendado

| Perfil de Práctica | vCPU | RAM | Disco | ISO Recomendada |
|---|---|---|---|---|
| **Servidor Linux (headless)** | 1–2 | 1–2 GB | 20 GB | Debian 12/13 netinst o Ubuntu 24.04 LTS Server |
| **Máquina Personal (desktop)** | 2 | 2–4 GB | 30 GB | Debian 12/13 o Ubuntu 24.04 LTS Desktop |

**Red recomendada:**
* **Adaptador en modo Puente (Bridged):** la VM recibe una IP de tu red local (ej. `192.168.1.x`) y puedes conectarte por SSH desde tu terminal principal exactamente igual que a un servidor remoto.
* **Alternativa (NAT + reenvío de puertos):** reenviar el puerto local `2222` al puerto `22` de la VM si prefieres aislarla de la LAN.

---

## 3. Configuración Inicial Tras Instalar el Sistema

Conéctate a la VM (consola o SSH) y ejecuta una sola vez la preparación mínima antes de tomar el snapshot base:

```bash
# 1. Actualizar índices y paquetes base
sudo apt update && sudo apt upgrade -y

# 2. Instalar herramientas mínimas de operación para los laboratorios
sudo apt install -y openssh-server sudo git curl

# 3. Verificar que SSH está activo y conocer la IP de la VM
sudo systemctl enable --now ssh
ip -brief addr
```

Si instalaste Debian y tu usuario aún no pertenece al grupo `sudo` (ejecutar como `root` con `su -`):

```bash
usermod -aG sudo <tu-usuario>
```

Cierra sesión y vuelve a entrar para que el grupo `sudo` surta efecto.

---

## 4. Crear el Snapshot Base (`00-clean-baseline`)

Antes de modificar cualquier archivo de seguridad (`ufw`, `sshd_config`, `sysctl`, `fail2ban`, `pam`):

1. Apaga limpiamente la VM (`sudo poweroff`) o déjala en estado estable.
2. En tu hipervisor (VirtualBox, VMware, Proxmox o Libvirt), crea un snapshot llamado **`00-clean-baseline`**.
3. Si alguna prueba te bloquea el acceso SSH o quieres repetir una práctica desde cero, restaura `00-clean-baseline` en segundos.

---

## 5. Clonar el Repositorio dentro de la VM

```bash
git clone https://github.com/JorgeDoicela/doiceladev.git
cd doiceladev
```

Para ejecutar las prácticas de una guía específica (ejemplo: Firewall UFW):

```bash
cd es/infraestructura/firewall-linux-ufw-netfilter-seguridad-servidores
sudo ./scripts/diagnose.sh
```
