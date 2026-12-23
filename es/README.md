> **Idioma / Language:** [English](../en/README.md) | **Español**

# DoicelaDev — Material Práctico, Configuraciones y Scripts (Español)

Árbol en español del repositorio complementario de [DoicelaDev](https://doiceladev.jorgedoicela.com) por Jorge Doicela.

Todo dentro de `es/` — guías paso a paso, comentarios en archivos de configuración, laboratorios Docker Compose y salida en consola de los scripts — está escrito 100% en español. Cada publicación tiene su espejo exacto en inglés en [`en/`](../en/README.md) con paridad técnica verificada automáticamente por CI (`i18n-manifest.json`).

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
| Infraestructura & Cloud | [`infraestructura/`](infraestructura/README.md) | [doiceladev.jorgedoicela.com/infrastructure](https://doiceladev.jorgedoicela.com/infrastructure) | Activo |
| Ciberseguridad | [`ciberseguridad/`](ciberseguridad/README.md) | [doiceladev.jorgedoicela.com/cybersecurity](https://doiceladev.jorgedoicela.com/cybersecurity) | En preparación |
| Tutoriales | [`tutoriales/`](tutoriales/README.md) | [doiceladev.jorgedoicela.com/tutorials](https://doiceladev.jorgedoicela.com/tutorials) | En preparación |
| Inteligencia Artificial | [`ia/`](ia/README.md) | [doiceladev.jorgedoicela.com/ai](https://doiceladev.jorgedoicela.com/ai) | En preparación |
| Proyectos | [`proyectos/`](proyectos/README.md) | [doiceladev.jorgedoicela.com/projects](https://doiceladev.jorgedoicela.com/projects) | En preparación |
| Blog | [`blog/`](blog/README.md) | [doiceladev.jorgedoicela.com/blog](https://doiceladev.jorgedoicela.com/blog) | En preparación |
| Noticias | [`noticias/`](noticias/README.md) | [doiceladev.jorgedoicela.com/news](https://doiceladev.jorgedoicela.com/news) | En preparación |
| Foro | [`foro/`](foro/README.md) | [doiceladev.jorgedoicela.com/forum](https://doiceladev.jorgedoicela.com/forum) | En preparación |

---

## Recomendación de Uso en Laboratorios

Todos los scripts y configuraciones de hardening están pensados para ejecutarse **a mano paso a paso** en máquinas virtuales limpias (Debian 12/13 o Ubuntu 24.04 LTS) con snapshots previos antes de aplicarlos en servidores en producción.

* **Recursos transversales:** [`compartido/`](compartido/README.md) (entornos de laboratorio, guías base y utilidades comunes).
* **Preparar tu VM de prácticas:** [`compartido/laboratorios/vm-debian-ubuntu.md`](compartido/laboratorios/vm-debian-ubuntu.md).
* **Reportar errores o aportar mejoras:** [`CONTRIBUTING.md`](CONTRIBUTING.md).

---

## Licencia

Este repositorio se distribuye bajo la licencia [MIT](../LICENSE).
