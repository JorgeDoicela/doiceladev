# Recursos Compartidos (`shared/`)

Esta carpeta agrupa guías base, entornos de laboratorio y utilidades transversales que se reutilizan en múltiples publicaciones del repositorio.

---

## Catálogo Actual

### Entornos de Laboratorio (`labs/`)

| Recurso | Archivo | Propósito |
|---|---|---|
| Preparación de VM limpia Debian / Ubuntu | [`labs/vm-debian-ubuntu.md`](labs/vm-debian-ubuntu.md) | Configurar una máquina virtual con snapshot base (`00-clean-baseline`) para practicar hardening sin riesgo. |

---

## Convención de Subcarpetas

Las subcarpetas se crean únicamente bajo demanda cuando exista contenido real:

* `labs/`: preparación de máquinas virtuales y entornos de prueba reproducibles.
* `guides/`: guías prerrequisito reutilizadas por varias publicaciones (ej. generación de llaves SSH, instalación base de Docker).
* `scripts/`: scripts transversales de diagnóstico o soporte independientes de un solo artículo.
