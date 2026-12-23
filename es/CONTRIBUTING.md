> **Idioma / Language:** [English](../en/CONTRIBUTING.md) | **Español**

# Guía de Contribuciones

Gracias por contribuir a **DoicelaDev**. Este repositorio utiliza una **arquitectura espejo bilingüe (`en/` + `es/`)** registrada en [`i18n-manifest.json`](../i18n-manifest.json) para que el público de habla inglesa y el hispanohablante tengan una experiencia 100% nativa, mientras CI garantiza paridad técnica exacta.

---

## 1. Reportar un Error

Si encuentras un fallo en un script, archivo de configuración o comando, abre un Issue incluyendo:

* Ruta exacta del archivo afectado (ej. `es/infraestructura/<slug>/scripts/verify.sh`).
* Distribución y versión de sistema operativo (`cat /etc/os-release` y `uname -sr`).
* Comando ejecutado y salida completa del error.

---

## 2. Enviar Mejoras (Pull Request)

1. Haz un fork del repositorio y crea una rama descriptiva (`fix/ufw-verify-check`, `docs/lab-vm-notes`).
2. Respeta la arquitectura **espejo bilingüe (`en/` ↔ `es/`)**:
   * Toda publicación debe existir en ambos árboles (`en/<module>/<en-slug>/` y `es/<modulo>/<es-slug>/`) y registrarse en [`i18n-manifest.json`](../i18n-manifest.json).
   * Mantén idénticos los nombres técnicos internos (`configs/`, `docker/`, `scripts/`, `99-hardening.conf`, `jail.local`, `diagnose.sh`, `verify.sh`, etc.).
   * Escribe comentarios y mensajes CLI claros en inglés puro dentro de `en/` y en español puro dentro de `es/`.
   * Las directivas técnicas reales en `configs/` y `docker/` deben mantenerse **100% idénticas** entre `en/` y `es/` (validado automáticamente en CI).
3. Mantén saltos de línea `LF` en todos los archivos (`.gitattributes`).
4. Asegura permisos de ejecución (`chmod +x`), `set -euo pipefail` y `export LC_ALL=C` en todos los scripts Bash.
5. Ejecuta el validador automático de calidad localmente antes de hacer push:
   ```bash
   ./.github/scripts/validate-repo.sh
   ```

---

## 3. Reglas de Seguridad Obligatorias

* **Cero secretos o credenciales reales:** No incluyas llaves privadas, tokens, contraseñas reales ni archivos `.env`.
* **IPs y dominios de ejemplo:** Usa exclusivamente rangos reservados para documentación (RFC 5737: `192.0.2.0/24`, `198.51.100.0/24`, `203.0.113.0/24`, IPv6 `2001:db8::/32` o redes privadas RFC 1918 como `192.168.1.0/24`) y dominios genéricos (`example.com`).
* **Scripts de verificación en solo lectura:** Los scripts `diagnose.sh` y `verify.sh` no deben modificar configuraciones del sistema ni reiniciar servicios.
