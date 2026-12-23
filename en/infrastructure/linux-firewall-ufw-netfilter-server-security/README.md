> **Language / Idioma:** **English** | [Español](../../../es/infraestructura/firewall-linux-ufw-netfilter-seguridad-servidores/README.md)

# Linux Firewalls: From Netfilter and UFW to Server Perimeter Security

Hands-on companion lab for the guide published on DoicelaDev:

* **Full article:** [Linux Firewalls: From Netfilter and UFW to Server Perimeter Security](https://doiceladev.jorgedoicela.com/infrastructure/firewall-linux-ufw-netfilter-seguridad-servidores)
* **Category:** Security & Hardening (`hardening`)
* **Tested on:** Debian 12/13 (Bookworm/Trixie) and Ubuntu 24.04 LTS ([how to prepare the practice VM](../../shared/labs/vm-debian-ubuntu.md))
* **Tags:** `firewall`, `linux`, `ufw`, `netfilter`, `security`, `hardening`, `sysadmin`, `debian`, `ubuntu`, `docker`, `fail2ban`, `nmap`, `ipv6`

---

## Folder Contents

```text
linux-firewall-ufw-netfilter-server-security/
├── README.md                            # Complete step-by-step guide (English)
├── configs/
│   ├── 99-hardening.conf                # Network & kernel sysctl profile (/etc/sysctl.d/99-hardening.conf)
│   ├── jail.local                       # Modern Fail2Ban with nftables + systemd (/etc/fail2ban/jail.local)
│   ├── ufw-before-rules.snippet         # IPv4 anti-scan rules for /etc/ufw/before.rules
│   ├── ufw-before6-rules.snippet        # IPv6 anti-scan rules for /etc/ufw/before6.rules
│   └── app-profile.example              # Custom UFW app profile example for /etc/ufw/applications.d/
├── docker/
│   ├── docker-compose.insecure-demo.yml # Controlled demo of Docker bypassing UFW (:8080)
│   └── docker-compose.secure.yml        # Secure loopback binding approach (127.0.0.1:5432)
└── scripts/
    ├── diagnose.sh                      # Baseline diagnostics ("before") — read-only
    ├── verify.sh                        # Automated verification ("after") — read-only
    └── audit-nmap.sh                    # External Nmap audit (IPv4/IPv6 + --anti-scan mode)
```

---

## Step-by-Step Hands-On Lab

### 1. Baseline Diagnostics ("Before")

```bash
sudo ./scripts/diagnose.sh
```

Equivalent manual inspection of the Netfilter backend and listening sockets:

```bash
sudo update-alternatives --display iptables
sudo ss -tlnp
```

### 2. Install Required Packages

```bash
sudo apt update
sudo apt install -y ufw nftables fail2ban python3-systemd
```

### 3. Dual-Stack IPv6, Anti-Lockout Safeguard, and Default Policies

Verify `/etc/default/ufw` has `IPV6=yes`:

```bash
grep -E '^IPV6=' /etc/default/ufw
```

Arm a `systemd` rollback timer (runs under PID 1, so it still fires if your SSH session drops), apply `Default Deny` policies, and allow SSH **before** enabling UFW:

```bash
# Safeguard: automatically disable UFW in 5 minutes if you lose access
sudo systemd-run --unit=ufw-safety-rollback --on-active=5m "$(command -v ufw)" disable

sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw default deny routed
sudo ufw limit 22/tcp comment 'SSH with anti-bruteforce rate limit'
sudo ufw logging low
sudo ufw enable
```

Open a **second terminal** and confirm you can establish a new SSH session. Only then cancel the rollback timer and verify it is no longer scheduled:

```bash
sudo systemctl stop ufw-safety-rollback.timer
systemctl list-timers 'ufw-safety-rollback*'
```

### 4. Granular Rules by Environment & `ufw app` Profiles

**Public Web Server (Cloud / VPS):**

```bash
sudo ufw allow 80/tcp comment 'HTTP'
sudo ufw allow 443/tcp comment 'HTTPS'
```

**Local Network Server (On-Premises / Home Lab):**

To restrict SSH strictly to your local subnet, add the scoped rule and **remove** the global `22/tcp` rule from Step 3 (otherwise SSH remains open to `Anywhere`):

```bash
sudo ufw limit from 192.168.1.0/24 to any port 22 proto tcp comment 'SSH local LAN'
# Verify access from your LAN in a second terminal, then delete the global rule:
sudo ufw delete limit 22/tcp
```

**Port Ranges (WebRTC UDP example):**

```bash
sudo ufw allow 10000:10100/udp comment 'WebRTC Media Range'
```

**Custom Application Profile (`ufw app`):**

```bash
sudo install -m 0644 configs/app-profile.example /etc/ufw/applications.d/custom-backend
sudo ufw app update CustomBackend
sudo ufw app info CustomBackend
# sudo ufw allow 'CustomBackend'
```

### 5. Docker vs. UFW Lab (Bypass & Mitigations)

**Demonstrating the bypass (lab VM only):**

When publishing `"8080:80"`, Docker creates a `DNAT` rule in `nat/PREROUTING` and routes traffic through `FORWARD`, skipping the `INPUT` chain where `ufw default deny incoming` lives:

```bash
docker compose -f docker/docker-compose.insecure-demo.yml up -d
# From another machine: port 8080 responds even though UFW enforces Default Deny
docker compose -f docker/docker-compose.insecure-demo.yml down
```

**Mitigation 1 (recommended): always bind internal ports to `127.0.0.1`:**

```bash
docker compose -f docker/docker-compose.secure.yml up -d
sudo ss -tlnp | grep 5432
# Must show 127.0.0.1:5432
docker compose -f docker/docker-compose.secure.yml down
```

**Mitigation 2 (Netfilter control): `DOCKER-USER` chain:**

> **Important:** `DOCKER-USER` is evaluated in `filter/FORWARD` **after** Docker's `DNAT`, so `--dport` is no longer `8080` — it is the container's internal port (`80`). To filter by the published host port, match the pre-DNAT port with `-m conntrack --ctorigdstport 8080`.

```bash
# Automatically detect the primary egress interface (e.g. ens18, enp0s3, eth0)
IFACE="$(ip route get 1.1.1.1 | awk '{for (i=1; i<=NF; i++) if ($i=="dev") {print $(i+1); exit}}')"

# Block external access to published port 8080 except from the LAN subnet
sudo iptables -I DOCKER-USER -i "${IFACE}" ! -s 192.168.1.0/24 -p tcp -m conntrack --ctorigdstport 8080 -j DROP
```

Note that a rule inserted directly via `iptables` is ephemeral (lost on reboot or Docker daemon restart). For production persistence, integrate it into `/etc/ufw/after.rules` or manage it with `netfilter-persistent`.

### 6. Anti-Scan Filtering in `/etc/ufw/before.rules` and `/etc/ufw/before6.rules`

UFW already drops `--ctstate INVALID` packets by default. Insert the anti-scan rules (NULL, real Xmas `FIN,PSH,URG`, and invalid TCP flag combinations) immediately **after** the existing `INVALID` rule inside `*filter` for both IPv4 and IPv6 to preserve Dual-Stack parity:

* IPv4: [`configs/ufw-before-rules.snippet`](configs/ufw-before-rules.snippet) → `/etc/ufw/before.rules`
* IPv6: [`configs/ufw-before6-rules.snippet`](configs/ufw-before6-rules.snippet) → `/etc/ufw/before6.rules`

```bash
sudo nano /etc/ufw/before.rules
sudo nano /etc/ufw/before6.rules
sudo ufw reload
```

### 7. Configure Fail2Ban over `nftables` + `systemd`

Review `ignoreip` (and `port` if you moved SSH off port `22`) in [`configs/jail.local`](configs/jail.local) before installing:

```bash
sudo install -m 0644 configs/jail.local /etc/fail2ban/jail.local
sudo systemctl enable --now fail2ban
sudo fail2ban-client status sshd
```

### 8. Network & Kernel Hardening (`sysctl`)

* If your server runs an asymmetric VPN (Tailscale or WireGuard), change `rp_filter = 1` to `2` in **both** `configs/99-hardening.conf` and `/etc/ufw/sysctl.conf` (UFW reloads its own `sysctl.conf` on start).
* Ensure the `nf_conntrack` kernel module is loaded at boot before `systemd-sysctl` runs:

```bash
echo 'nf_conntrack' | sudo tee /etc/modules-load.d/nf_conntrack.conf >/dev/null
sudo modprobe nf_conntrack
sudo install -m 0644 configs/99-hardening.conf /etc/sysctl.d/99-hardening.conf
sudo sysctl --system
```

### 9. Local Verification ("After") & External Nmap Audit

Inside the VM:

```bash
sudo ./scripts/verify.sh
```

From another machine on the network (your workstation or test VM) against your own infrastructure:

```bash
# SYN Stealth scan with --reason (auto-detects IPv4 or IPv6)
sudo ./scripts/audit-nmap.sh <VM_IP>

# Full validation including NULL (-sN) and Xmas (-sX) anti-scan checks
sudo ./scripts/audit-nmap.sh --anti-scan <VM_IP>
```

### 10. Monitoring Drops & Daily Operations

```bash
# Stream blocked packets in real time (use -F for literal match, not regex)
sudo journalctl -k -f | grep -F '[UFW BLOCK]'

# Inspect active nftables tables (includes UFW and Fail2Ban's inet f2b-table)
sudo nft list tables

# Daily operations
sudo ufw status verbose
sudo ufw status numbered
# sudo ufw delete <rule_number>
# sudo ufw reload
```
