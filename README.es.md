> [English](README.md) | **Español**

# DoicelaDev — Material Práctico, Configuraciones y Scripts

Repositorio complementario de [DoicelaDev](https://doiceladev.jorgedoicela.com) por Jorge Doicela.

Todas las guías, comentarios en archivos de configuración, laboratorios Docker Compose y salida en consola en español viven dentro de `es/`, reflejados 1:1 con inglés en `en/` y verificados automáticamente por GitHub Actions CI mediante [`i18n-manifest.json`](i18n-manifest.json).

---

## Laboratorio Destacado

* [Firewall en Linux: De Netfilter y UFW a la Seguridad Perimetral de Servidores](es/infraestructura/firewall-linux-ufw-netfilter-seguridad-servidores/README.md)

---

## Estructura

Cada módulo corresponde 1:1 con una sección de la plataforma web:

```text
es/<modulo>/<slug-en-espanol>/
├── README.md        # Guía práctica completa paso a paso (Español)
├── configs/         # Archivos de configuración con comentarios detallados en español
├── docker/          # Laboratorios Docker Compose opcionales
└── scripts/         # Scripts de diagnóstico ("antes"), verificación ("después") y auditoría
```

### Módulos

| Módulo | Carpeta | Portal Web | Estado |
|---|---|---|---|
| Infraestructura & Cloud | [`es/infraestructura/`](es/infraestructura/README.md) | [doiceladev.jorgedoicela.com/infrastructure](https://doiceladev.jorgedoicela.com/infrastructure) | Activo |
| Ciberseguridad | [`es/ciberseguridad/`](es/ciberseguridad/README.md) | [doiceladev.jorgedoicela.com/cybersecurity](https://doiceladev.jorgedoicela.com/cybersecurity) | En preparación |
| Tutoriales | [`es/tutoriales/`](es/tutoriales/README.md) | [doiceladev.jorgedoicela.com/tutorials](https://doiceladev.jorgedoicela.com/tutorials) | En preparación |
| Inteligencia Artificial | [`es/ia/`](es/ia/README.md) | [doiceladev.jorgedoicela.com/ai](https://doiceladev.jorgedoicela.com/ai) | En preparación |
| Proyectos | [`es/proyectos/`](es/proyectos/README.md) | [doiceladev.jorgedoicela.com/projects](https://doiceladev.jorgedoicela.com/projects) | En preparación |
| Blog | [`es/blog/`](es/blog/README.md) | [doiceladev.jorgedoicela.com/blog](https://doiceladev.jorgedoicela.com/blog) | En preparación |
| Noticias | [`es/noticias/`](es/noticias/README.md) | [doiceladev.jorgedoicela.com/news](https://doiceladev.jorgedoicela.com/news) | En preparación |
| Foro | [`es/foro/`](es/foro/README.md) | [doiceladev.jorgedoicela.com/forum](https://doiceladev.jorgedoicela.com/forum) | En preparación |

---

## Recomendación de Uso en Laboratorios

Todos los scripts y configuraciones de hardening están pensados para ejecutarse **a mano paso a paso** en máquinas virtuales limpias (Debian 12/13 o Ubuntu 24.04 LTS) con snapshots previos antes de aplicarlos en servidores en producción.

* **Recursos transversales:** [`es/compartido/`](es/compartido/README.md) (entornos de laboratorio, guías base y utilidades comunes).
* **Preparar tu VM de prácticas:** [`es/compartido/laboratorios/vm-debian-ubuntu.md`](es/compartido/laboratorios/vm-debian-ubuntu.md).
* **Reportar errores o aportar mejoras:** [`CONTRIBUTING.es.md`](CONTRIBUTING.es.md).

---

## Licencia

Este repositorio se distribuye bajo la licencia [MIT](LICENSE).
