# Guía de Contribuciones

Gracias por contribuir a **DoicelaDev**. Este repositorio agrupa archivos de configuración, scripts y laboratorios prácticos que acompañan a las guías publicadas en [doiceladev.jorgedoicela.com](https://doiceladev.jorgedoicela.com).

---

## 1. Reportar un Error

Si encuentras un fallo en un script, archivo de configuración o comando, abre un Issue incluyendo:

* Ruta exacta del archivo afectado (ej. `infrastructure/<slug>/scripts/verify.sh`).
* Distribución y versión de sistema operativo (`cat /etc/os-release` y `uname -sr`).
* Comando ejecutado y salida completa del error.

---

## 2. Enviar Mejoras (Pull Request)

1. Haz un fork del repositorio y crea una rama descriptiva (`fix/ufw-verify-check`, `docs/lab-vm-notes`).
2. Respeta la estructura del repositorio:
   * Publicaciones: `<modulo>/<slug-del-articulo>/` con `README.md`, `configs/` y `scripts/` según corresponda.
   * Recursos transversales reutilizados por varios módulos: `shared/{labs,guides,scripts}/`.
3. Mantén saltos de línea `LF` en todos los archivos (configurado en `.gitattributes`).
4. Valida cualquier script Bash antes de subirlo:
   ```bash
   bash -n ruta/al/script.sh
   ```
5. Si tienes `shellcheck` instalado, verifica que no existan advertencias críticas:
   ```bash
   shellcheck ruta/al/script.sh
   ```

---

## 3. Reglas de Seguridad Obligatorias

* **Cero secretos o credenciales reales:** No incluyas llaves privadas, tokens, contraseñas reales ni archivos `.env`.
* **IPs y dominios de ejemplo:** Usa exclusivamente rangos reservados para documentación (RFC 5737: `192.0.2.0/24`, `198.51.100.0/24`, `203.0.113.0/24` o redes privadas como `192.168.1.0/24`) y dominios genéricos (`example.com`).
* **Scripts de verificación en solo lectura:** Los scripts `diagnose.sh` y `verify.sh` no deben modificar configuraciones del sistema ni reiniciar servicios.
