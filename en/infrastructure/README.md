> **Language / Idioma:** **English** | [Español](../../es/infraestructura/README.md)

# Infrastructure & Cloud (`en/infrastructure/`)

Configuration files, diagnostic scripts, and hands-on labs for the [Infrastructure & Cloud](https://doiceladev.jorgedoicela.com/infrastructure) section of DoicelaDev.

---

## Publication Catalog

### Security & Hardening (`hardening`)

| Publication | Folder | Environment | Tags | Web Article |
|---|---|---|---|---|
| Linux Firewalls: From Netfilter and UFW to Server Perimeter Security | [`linux-firewall-ufw-netfilter-server-security/`](linux-firewall-ufw-netfilter-server-security/README.md) | Debian 12/13 / Ubuntu 24.04 | `firewall`, `linux`, `ufw`, `netfilter`, `fail2ban`, `sysctl`, `docker`, `nmap`, `ipv6` | [Read guide](https://doiceladev.jorgedoicela.com/infrastructure/firewall-linux-ufw-netfilter-seguridad-servidores) |

---

## Convention for New Publications

Each new Infrastructure guide is added under `en/infrastructure/<english-slug>/` with its Spanish mirror under `es/infraestructura/<spanish-slug>/`, registered in [`i18n-manifest.json`](../../i18n-manifest.json):

```text
en/infrastructure/<english-slug>/
├── README.md
├── configs/
├── docker/          # Optional
└── scripts/
```
