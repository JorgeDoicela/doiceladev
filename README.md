# DoicelaDev — Material Práctico, Configuraciones y Scripts

Repositorio complementario de la plataforma [DoicelaDev](https://doiceladev.jorgedoicela.com) por Jorge Doicela.

Aquí viven los archivos de configuración, scripts de diagnóstico, scripts de verificación y laboratorios que acompañan a las guías técnicas y videos publicados en la web. Los artículos completos, diagramas y análisis detallados se encuentran en el portal web.

---

## Estructura del Repositorio

Cada módulo del repositorio corresponde 1:1 con una sección de la plataforma web. Dentro de cada módulo, cada publicación tiene su propia carpeta usando el mismo `slug` de la URL del artículo:

```text
<modulo>/<slug-del-articulo>/
├── README.md      # Resumen rápido, enlace al artículo y pasos de uso
├── configs/       # Archivos de configuración listos para estudiar o aplicar
└── scripts/       # Scripts de diagnóstico ("antes") y verificación ("después")
```

### Módulos

| Módulo | Carpeta | Portal Web | Estado |
|---|---|---|---|
| Infraestructura & Cloud | [`infrastructure/`](infrastructure/README.md) | [doiceladev.jorgedoicela.com/infrastructure](https://doiceladev.jorgedoicela.com/infrastructure) | Activo |
| Ciberseguridad | [`cybersecurity/`](cybersecurity/README.md) | [doiceladev.jorgedoicela.com/cybersecurity](https://doiceladev.jorgedoicela.com/cybersecurity) | En preparación |
| Tutoriales | [`tutorials/`](tutorials/README.md) | [doiceladev.jorgedoicela.com/tutorials](https://doiceladev.jorgedoicela.com/tutorials) | En preparación |
| Inteligencia Artificial | [`ai/`](ai/README.md) | [doiceladev.jorgedoicela.com/ai](https://doiceladev.jorgedoicela.com/ai) | En preparación |
| Proyectos | [`projects/`](projects/README.md) | [doiceladev.jorgedoicela.com/projects](https://doiceladev.jorgedoicela.com/projects) | En preparación |
| Blog | [`blog/`](blog/README.md) | [doiceladev.jorgedoicela.com/blog](https://doiceladev.jorgedoicela.com/blog) | En preparación |
| Noticias | [`news/`](news/README.md) | [doiceladev.jorgedoicela.com/news](https://doiceladev.jorgedoicela.com/news) | En preparación |
| Foro | [`forum/`](forum/README.md) | [doiceladev.jorgedoicela.com/forum](https://doiceladev.jorgedoicela.com/forum) | En preparación |

---

## Recomendación de Uso en Laboratorios

Todos los scripts y configuraciones de hardening están pensados para ejecutarse **a mano paso a paso** en máquinas virtuales limpias (Debian 12/13 o Ubuntu 24.04 LTS) con snapshots previos antes de aplicarlos en servidores en producción.

* **Recursos transversales:** [`shared/`](shared/README.md) (entornos de laboratorio, guías base y scripts comunes).
* **Preparar tu VM de prácticas:** [`shared/labs/vm-debian-ubuntu.md`](shared/labs/vm-debian-ubuntu.md).
* **Reportar errores o aportar mejoras:** [`CONTRIBUTING.md`](CONTRIBUTING.md).

---

## Licencia

Este repositorio se distribuye bajo la licencia [MIT](LICENSE). Puedes usar, copiar, modificar y compartir libremente los scripts y configuraciones manteniendo la atribución original.
