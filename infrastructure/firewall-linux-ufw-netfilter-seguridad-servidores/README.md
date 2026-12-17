# Firewall en Linux: De Netfilter y UFW a la Seguridad Perimetral de Servidores

Material práctico acompañante de la guía publicada en DoicelaDev:

* **Artículo completo:** [Firewall en Linux: De Netfilter y UFW a la Seguridad Perimetral de Servidores](https://doiceladev.jorgedoicela.com/infrastructure/firewall-linux-ufw-netfilter-seguridad-servidores)
* **Categoría:** Seguridad & Bastionado (`hardening`)
* **Entorno probado:** Debian 12/13 (Bookworm/Trixie) y Ubuntu 24.04 LTS ([cómo preparar la VM de prácticas](../../shared/labs/vm-debian-ubuntu.md))
* **Etiquetas:** `firewall`, `linux`, `ufw`, `netfilter`, `security`, `hardening`, `sysadmin`, `debian`, `ubuntu`, `docker`, `fail2ban`, `nmap`, `ipv6`

---

## Contenido de esta Carpeta

```text
firewall-linux-ufw-netfilter-seguridad-servidores/
├── README.md                            # Guía práctica completa paso a paso
├── configs/
│   ├── 99-hardening.conf                # Perfil sysctl de red y kernel (/etc/sysctl.d/99-hardening.conf)
│   ├── jail.local                       # Fail2Ban moderno con nftables y systemd (/etc/fail2ban/jail.local)
│   ├── ufw-before-rules.snippet         # Reglas anti-scan para /etc/ufw/before.rules
│   └── app-profile.example              # Perfil personalizado de ejemplo para /etc/ufw/applications.d/
├── docker/
│   ├── docker-compose.insecure-demo.yml # Demo controlada del bypass de Docker sobre UFW (:8080)
│   └── docker-compose.secure.yml        # Enfoque seguro enlazado a loopback (127.0.0.1:5432)
└── scripts/
    ├── diagnose.sh                      # Diagnóstico inicial ("antes") — solo lectura
    ├── verify.sh                        # Checklist automatizado ("después") — solo lectura
    └── audit-nmap.sh                    # Auditoría externa con Nmap (ejecutar desde otra máquina)
```

---

## Práctica Manual Paso a Paso

### 1. Diagnóstico inicial ("Antes")

```bash
chmod +x scripts/diagnose.sh scripts/verify.sh scripts/audit-nmap.sh
sudo ./scripts/diagnose.sh
```

Inspección manual equivalente de backend Netfilter y sockets abiertos:

```bash
sudo update-alternatives --display iptables
sudo ss -tlnp
```

### 2. Instalar paquetes necesarios

```bash
sudo apt update
sudo apt install -y ufw nftables fail2ban python3-systemd
```

### 3. Soporte Dual-Stack IPv6, salvaguarda anti-lockout y políticas base

Verifica que `/etc/default/ufw` contenga `IPV6=yes`:

```bash
grep -E '^IPV6=' /etc/default/ufw
```

Activa un temporizador de rescate con `systemd` (se ejecuta incluso si se corta la sesión SSH), aplica políticas `Default Deny` y autoriza SSH **antes** de encender UFW:

```bash
# Salvaguarda: desactiva UFW en 5 minutos si pierdes el acceso
sudo systemd-run --unit=ufw-safety-rollback --on-active=5m /usr/sbin/ufw disable

sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw default deny routed
sudo ufw limit 22/tcp comment 'SSH con rate limit anti-bruteforce'
sudo ufw logging low
sudo ufw enable
```

Abre una **segunda terminal** y confirma que puedes iniciar una nueva sesión SSH. Solo entonces cancela el temporizador:

```bash
sudo systemctl stop ufw-safety-rollback.timer
```

### 4. Reglas granulares por entorno y perfiles `ufw app`

**Servidor web público (Cloud / VPS):**

```bash
sudo ufw allow 80/tcp comment 'HTTP'
sudo ufw allow 443/tcp comment 'HTTPS'
```

**Servidor en red local (On-Premises / Home Lab):**

```bash
sudo ufw allow from 192.168.1.0/24 to any port 22 proto tcp comment 'SSH LAN local'
```

**Rangos de puertos (ejemplo WebRTC UDP):**

```bash
sudo ufw allow 10000:10100/udp comment 'Rango WebRTC Media'
```

**Perfil personalizado de aplicación (`ufw app`):**

```bash
sudo install -m 0644 configs/app-profile.example /etc/ufw/applications.d/custom-backend
sudo ufw app update CustomBackend
sudo ufw app info CustomBackend
# sudo ufw allow 'CustomBackend'
```

### 5. Laboratorio Docker vs. UFW (Bypass y Mitigaciones)

**Demostración del problema (solo en VM de laboratorio):**

```bash
docker compose -f docker/docker-compose.insecure-demo.yml up -d
# Desde otra maquina: el puerto 8080 responde aunque UFW tenga Default Deny
docker compose -f docker/docker-compose.insecure-demo.yml down
```

**Mitigación 1 (recomendada): enlazar siempre a `127.0.0.1`:**

```bash
docker compose -f docker/docker-compose.secure.yml up -d
sudo ss -tlnp | grep 5432
# Debe mostrar 127.0.0.1:5432
docker compose -f docker/docker-compose.secure.yml down
```

**Mitigación 2 (control en Netfilter): cadena `DOCKER-USER`:**

```bash
# Ejemplo: bloquear acceso externo al puerto 8080 en eth0 salvo la subred LAN
sudo iptables -I DOCKER-USER -i eth0 ! -s 192.168.1.0/24 -p tcp --dport 8080 -j DROP
```

### 6. Filtrado anti-scan en `/etc/ufw/before.rules`

Inserta las reglas de [`configs/ufw-before-rules.snippet`](configs/ufw-before-rules.snippet) dentro de la sección `*filter` de `/etc/ufw/before.rules` (antes de `COMMIT`) y recarga UFW:

```bash
sudo nano /etc/ufw/before.rules
sudo ufw reload
```

### 7. Configurar Fail2Ban sobre `nftables` + `systemd`

```bash
sudo install -m 0644 configs/jail.local /etc/fail2ban/jail.local
sudo systemctl enable --now fail2ban
sudo fail2ban-client status sshd
```

### 8. Endurecimiento de red y kernel (`sysctl`)

Si el servidor utiliza una VPN con ruteo asimétrico (Tailscale o WireGuard), cambia `rp_filter = 1` por `2` en `configs/99-hardening.conf` antes de instalarlo.

```bash
sudo install -m 0644 configs/99-hardening.conf /etc/sysctl.d/99-hardening.conf
sudo sysctl --system
```

### 9. Verificación local ("Después") y auditoría externa con Nmap

Dentro de la VM:

```bash
sudo ./scripts/verify.sh
```

Desde otra máquina de la red (PC principal o VM atacante):

```bash
sudo ./scripts/audit-nmap.sh <IP_DE_LA_VM>
```

### 10. Monitoreo de bloqueos y comandos diarios

```bash
# Ver paquetes bloqueados en tiempo real
sudo journalctl -k -f | grep '[UFW BLOCK]'

# Operacion diaria
sudo ufw status verbose
sudo ufw status numbered
# sudo ufw delete <numero>
# sudo ufw reload
```
