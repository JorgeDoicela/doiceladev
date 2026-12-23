> [English](../../en/infrastructure/README.md) | **Español**

# Infraestructura y Cloud

Archivos de configuración, scripts de diagnóstico y laboratorios prácticos correspondientes a la sección [Infraestructura y Cloud](https://doiceladev.jorgedoicela.com/infrastructure) de DoicelaDev.

---

## Catálogo de publicaciones

### Seguridad y hardening (`hardening`)

| Publicación | Carpeta | Entorno | Etiquetas | Artículo Web |
|---|---|---|---|---|
| Firewall en Linux: De Netfilter y UFW a la Seguridad Perimetral de Servidores | [`firewall-linux-ufw-netfilter-seguridad-servidores/`](firewall-linux-ufw-netfilter-seguridad-servidores/README.md) | Debian 12/13 / Ubuntu 24.04 | `firewall`, `linux`, `ufw`, `netfilter`, `fail2ban`, `sysctl`, `docker`, `nmap`, `ipv6` | [Leer guía](https://doiceladev.jorgedoicela.com/infrastructure/firewall-linux-ufw-netfilter-seguridad-servidores) |

---

## Convención para nuevas publicaciones

Cada nueva guía de Infraestructura se agrega en `es/infraestructura/<slug-en-espanol>/` con su espejo en inglés en `en/infrastructure/<slug-en-ingles>/`, registrados en [`i18n-manifest.json`](../../i18n-manifest.json):

```text
es/infraestructura/<slug-en-espanol>/
├── README.md
├── configs/
├── docker/          # Opcional
└── scripts/
```
