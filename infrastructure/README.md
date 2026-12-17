# Infraestructura & Cloud (`infrastructure/`)

Archivos de configuración, scripts de diagnóstico y laboratorios prácticos correspondientes a la sección [Infraestructura & Cloud](https://doiceladev.jorgedoicela.com/infrastructure) de DoicelaDev.

---

## Catálogo de Publicaciones

### Seguridad & Bastionado (`hardening`)

| Publicación | Carpeta | Entorno | Etiquetas | Artículo Web |
|---|---|---|---|---|
| Firewall en Linux: De Netfilter y UFW a la Seguridad Perimetral de Servidores | [`firewall-linux-ufw-netfilter-seguridad-servidores/`](firewall-linux-ufw-netfilter-seguridad-servidores/README.md) | Debian 13 / Ubuntu 24.04 | `firewall`, `linux`, `ufw`, `netfilter`, `fail2ban`, `sysctl`, `docker`, `nmap`, `ipv6` | [Leer guía](https://doiceladev.jorgedoicela.com/infrastructure/firewall-linux-ufw-netfilter-seguridad-servidores) |

---

## Convención para Nuevas Publicaciones

Cada nueva guía de Infraestructura se agrega como una carpeta directa dentro de `infrastructure/` usando el mismo `slug` que en el portal web:

```text
infrastructure/<slug-del-articulo>/
├── README.md
├── configs/
└── scripts/
```
