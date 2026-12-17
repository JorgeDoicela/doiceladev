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
├── README.md                          # Guía rápida de práctica manual
├── configs/
│   ├── 99-hardening.conf              # Perfil sysctl de red y kernel (/etc/sysctl.d/99-hardening.conf)
│   ├── jail.local                     # Fail2Ban moderno con nftables y systemd (/etc/fail2ban/jail.local)
│   ├── ufw-before-rules.snippet       # Reglas anti-scan para /etc/ufw/before.rules
│   └── app-profile.example            # Perfil personalizado de ejemplo para /etc/ufw/applications.d/
└── scripts/
    ├── diagnose.sh                    # Diagnóstico inicial ("antes") — solo lectura
    └── verify.sh                      # Checklist automatizado ("después") — solo lectura
```

---

## Flujo de Práctica Manual (Paso a Paso en VM Limpia)

### 1. Diagnóstico inicial ("Antes")

```bash
chmod +x scripts/diagnose.sh scripts/verify.sh
sudo ./scripts/diagnose.sh
```

### 2. Instalar paquetes necesarios

```bash
sudo apt update
sudo apt install -y ufw nftables fail2ban python3-systemd
```

### 3. Activar soporte Dual-Stack IPv6 y políticas por defecto en UFW

Verificar que `/etc/default/ufw` contenga `IPV6=yes`. Luego configurar políticas restrictivas y autorizar SSH **antes** de activar el firewall:

```bash
# Salvaguarda anti-lockout con systemd (se ejecuta aunque se corte la sesion SSH)
sudo systemd-run --unit=ufw-safety-rollback --on-active=5m /usr/sbin/ufw disable

sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw default deny routed
sudo ufw limit 22/tcp comment 'SSH con rate limit anti-bruteforce'
sudo ufw logging low
sudo ufw enable
```

Probar una **nueva sesión SSH** en otra terminal antes de cancelar el temporizador de rescate:

```bash
sudo systemctl stop ufw-safety-rollback.timer
```

Para servidores web públicos, agregar:

```bash
sudo ufw allow 80/tcp comment 'HTTP'
sudo ufw allow 443/tcp comment 'HTTPS'
```

### 4. Filtrado de paquetes inválidos y escaneos stealth (`before.rules`)

Insertar las reglas de [`configs/ufw-before-rules.snippet`](configs/ufw-before-rules.snippet) en `/etc/ufw/before.rules` (en la sección `*filter`, antes del `COMMIT`) y recargar UFW:

```bash
sudo ufw reload
```

### 5. Configurar Fail2Ban sobre `nftables` + `systemd`

```bash
sudo install -m 0644 configs/jail.local /etc/fail2ban/jail.local
sudo systemctl enable --now fail2ban
sudo fail2ban-client status sshd
```

### 6. Aplicar hardening de red y kernel (`sysctl`)

Si el servidor usa una VPN con enrutamiento asimétrico (Tailscale o WireGuard), cambiar `rp_filter = 1` por `2` antes de copiar el archivo.

```bash
sudo install -m 0644 configs/99-hardening.conf /etc/sysctl.d/99-hardening.conf
sudo sysctl --system
```

### 7. Verificación ("Después")

```bash
sudo ./scripts/verify.sh
```

Desde una máquina externa (para confirmar estado `filtered` en puertos cerrados):

```bash
nmap -sS -Pn -p 22,80,443,3000,5432 <IP_DEL_SERVIDOR>
```
