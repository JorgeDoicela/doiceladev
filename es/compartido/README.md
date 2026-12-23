> **Idioma / Language:** [English](../../en/shared/README.md) | **Español**

# Recursos Compartidos (`es/compartido/`)

Esta carpeta agrupa guías base, entornos de laboratorio y utilidades transversales que se reutilizan en múltiples publicaciones del árbol en español.

---

## Catálogo Actual

### Entornos de Laboratorio (`laboratorios/`)

| Recurso | Archivo | Propósito |
|---|---|---|
| Preparación de VM limpia Debian / Ubuntu | [`laboratorios/vm-debian-ubuntu.md`](laboratorios/vm-debian-ubuntu.md) | Configurar una máquina virtual con snapshot base (`00-clean-baseline`) para practicar hardening sin riesgo. |

---

## Convención de Subcarpetas

Las subcarpetas se crean únicamente bajo demanda cuando exista contenido real:

* `laboratorios/`: preparación de máquinas virtuales y entornos de prueba reproducibles.
* `guias/`: guías prerrequisito reutilizadas por varias publicaciones (ej. generación de llaves SSH, instalación base de Docker).
* `scripts/`: scripts transversales de diagnóstico o soporte independientes de un solo artículo.
