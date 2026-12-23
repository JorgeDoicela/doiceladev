> **Idioma / Language:** [English](../../../en/infrastructure/linux-firewall-ufw-netfilter-server-security/README.md) | **Español**

# Firewall en Linux: De Netfilter y UFW a la Seguridad Perimetral de Servidores

Material práctico acompañante de la guía publicada en DoicelaDev:

* **Artículo completo:** [Firewall en Linux: De Netfilter y UFW a la Seguridad Perimetral de Servidores](https://doiceladev.jorgedoicela.com/infrastructure/firewall-linux-ufw-netfilter-seguridad-servidores)
* **Categoría:** Seguridad & Bastionado (`hardening`)
* **Entorno probado:** Debian 12/13 (Bookworm/Trixie) y Ubuntu 24.04 LTS ([cómo preparar la VM de prácticas](../../compartido/laboratorios/vm-debian-ubuntu.md))
* **Etiquetas:** `firewall`, `linux`, `ufw`, `netfilter`, `security`, `hardening`, `sysadmin`, `debian`, `ubuntu`, `docker`, `fail2ban`, `nmap`, `ipv6`

---

## Contenido de esta Carpeta

```text
firewall-linux-ufw-netfilter-seguridad-servidores/
├── README.md                            # Guía práctica completa paso a paso (Español)
├── configs/
│   ├── 99-hardening.conf                # Perfil sysctl de red y kernel (/etc/sysctl.d/99-hardening.conf)
│   ├── jail.local                       # Fail2Ban moderno con nftables y systemd (/etc/fail2ban/jail.local)
│   ├── ufw-before-rules.snippet         # Reglas anti-scan IPv4 para /etc/ufw/before.rules
│   ├── ufw-before6-rules.snippet        # Reglas anti-scan IPv6 para /etc/ufw/before6.rules
│   └── app-profile.example              # Perfil personalizado de ejemplo para /etc/ufw/applications.d/
├── docker/
│   ├── docker-compose.insecure-demo.yml # Demo controlada del bypass de Docker sobre UFW (:8080)
│   └── docker-compose.secure.yml        # Enfoque seguro enlazado a loopback (127.0.0.1:5432)
└── scripts/
    ├── diagnose.sh                      # Diagnóstico inicial ("antes") — solo lectura
    ├── verify.sh                        # Checklist automatizado ("después") — solo lectura
    └── audit-nmap.sh                    # Auditoría externa con Nmap (IPv4/IPv6 + modo --anti-scan)
```

---

## Práctica Manual Paso a Paso

### 1. Diagnóstico inicial ("Antes")

```bash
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

Activa un temporizador de rescate con `systemd` (corre bajo PID 1, así que se ejecuta incluso si se corta la sesión SSH), aplica políticas `Default Deny` y autoriza SSH **antes** de encender UFW:

```bash
# Salvaguarda: desactiva UFW en 5 minutos si pierdes el acceso
sudo systemd-run --unit=ufw-safety-rollback --on-active=5m "$(command -v ufw)" disable

sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw default deny routed
sudo ufw limit 22/tcp comment 'SSH con rate limit anti-bruteforce'
sudo ufw logging low
sudo ufw enable
```

Abre una **segunda terminal** y confirma que puedes iniciar una nueva sesión SSH. Solo entonces cancela el temporizador y verifica que ya no quede programado:

```bash
sudo systemctl stop ufw-safety-rollback.timer
systemctl list-timers 'ufw-safety-rollback*'
```

### 4. Reglas granulares por entorno y perfiles `ufw app`

**Servidor web público (Cloud / VPS):**

```bash
sudo ufw allow 80/tcp comment 'HTTP'
sudo ufw allow 443/tcp comment 'HTTPS'
```

**Servidor en red local (On-Premises / Home Lab):**

Si deseas restringir SSH únicamente a tu subred local, añade la regla acotada y **elimina** la regla genérica `22/tcp` abierta a `Anywhere` del Paso 3 (de lo contrario SSH seguirá expuesto globalmente):

```bash
sudo ufw limit from 192.168.1.0/24 to any port 22 proto tcp comment 'SSH LAN local'
# Verifica el acceso desde tu LAN en una segunda terminal y luego elimina la regla global:
sudo ufw delete limit 22/tcp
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

Al publicar `"8080:80"`, Docker aplica `DNAT` en `nat/PREROUTING` y enruta el paquete por `FORWARD`, saltándose la cadena `INPUT` donde vive `ufw default deny incoming`:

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

> **Importante:** `DOCKER-USER` se evalúa en `filter/FORWARD` **después** del `DNAT` de Docker, por lo que `--dport` ya no es `8080` sino el puerto interno del contenedor (`80`). Para filtrar por el puerto publicado del host usa `-m conntrack --ctorigdstport 8080`.

```bash
# Detectar automaticamente la interfaz principal saliente (ej. ens18, enp0s3, eth0)
IFACE="$(ip route get 1.1.1.1 | awk '{for (i=1; i<=NF; i++) if ($i=="dev") {print $(i+1); exit}}')"

# Bloquear acceso externo al puerto publicado 8080 salvo la subred LAN
sudo iptables -I DOCKER-USER -i "${IFACE}" ! -s 192.168.1.0/24 -p tcp -m conntrack --ctorigdstport 8080 -j DROP
```

Ten en cuenta que una regla insertada directamente con `iptables` es volátil (se pierde al reiniciar el servidor o el servicio `docker`). Para persistencia en producción, intégrala en `/etc/ufw/after.rules` o mediante `netfilter-persistent`.

### 6. Filtrado anti-scan en `/etc/ufw/before.rules` y `/etc/ufw/before6.rules`

UFW ya incluye por defecto el descarte de paquetes `--ctstate INVALID`. Inserta las reglas anti-scan (NULL, Xmas real `FIN,PSH,URG` y combinaciones TCP inválidas) justo **después** de la regla `INVALID` existente dentro de `*filter` tanto en IPv4 como en IPv6 para mantener paridad Dual-Stack:

* IPv4: [`configs/ufw-before-rules.snippet`](configs/ufw-before-rules.snippet) → `/etc/ufw/before.rules`
* IPv6: [`configs/ufw-before6-rules.snippet`](configs/ufw-before6-rules.snippet) → `/etc/ufw/before6.rules`

```bash
sudo nano /etc/ufw/before.rules
sudo nano /etc/ufw/before6.rules
sudo ufw reload
```

### 7. Configurar Fail2Ban sobre `nftables` + `systemd`

Revisa `ignoreip` (y `port` si cambiaste SSH del puerto `22`) en [`configs/jail.local`](configs/jail.local) antes de instalarlo:

```bash
sudo install -m 0644 configs/jail.local /etc/fail2ban/jail.local
sudo systemctl enable --now fail2ban
sudo fail2ban-client status sshd
```

### 8. Endurecimiento de red y kernel (`sysctl`)

* Si el servidor utiliza una VPN con ruteo asimétrico (Tailscale o WireGuard), cambia `rp_filter = 1` por `2` tanto en `configs/99-hardening.conf` como en `/etc/ufw/sysctl.conf` (UFW recarga su propio `sysctl.conf` al iniciar).
* Para garantizar que el módulo `nf_conntrack` esté disponible al arranque antes de `systemd-sysctl`, regístralo en `/etc/modules-load.d/nf_conntrack.conf`:

```bash
echo 'nf_conntrack' | sudo tee /etc/modules-load.d/nf_conntrack.conf >/dev/null
sudo modprobe nf_conntrack
sudo install -m 0644 configs/99-hardening.conf /etc/sysctl.d/99-hardening.conf
sudo sysctl --system
```

### 9. Verificación local ("Después") y auditoría externa con Nmap

Dentro de la VM:

```bash
sudo ./scripts/verify.sh
```

Desde otra máquina de la red (PC principal o VM atacante) sobre tu propia infraestructura:

```bash
# Escaneo SYN Stealth con --reason (detecta IPv4 o IPv6 automaticamente)
sudo ./scripts/audit-nmap.sh <IP_DE_LA_VM>

# Validacion completa incluyendo pruebas anti-scan NULL (-sN) y Xmas (-sX)
sudo ./scripts/audit-nmap.sh --anti-scan <IP_DE_LA_VM>
```

### 10. Monitoreo de bloqueos y comandos diarios

```bash
# Ver paquetes bloqueados en tiempo real (usar -F para busqueda literal, no regex)
sudo journalctl -k -f | grep -F '[UFW BLOCK]'

# Inspeccionar reglas efectivas en nftables (incluye UFW y la tabla inet f2b-table de Fail2Ban)
sudo nft list tables

# Operacion diaria
sudo ufw status verbose
sudo ufw status numbered
# sudo ufw delete <numero>
# sudo ufw reload
```
