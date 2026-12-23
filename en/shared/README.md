> **Language / Idioma:** **English** | [Español](../../es/compartido/README.md)

# Shared Resources (`en/shared/`)

This folder holds base guides, lab environments, and cross-cutting utilities reused across multiple publications in the English tree.

---

## Current Catalog

### Lab Environments (`labs/`)

| Resource | File | Purpose |
|---|---|---|
| Clean Debian / Ubuntu VM Preparation | [`labs/vm-debian-ubuntu.md`](labs/vm-debian-ubuntu.md) | Provision a virtual machine with a clean baseline snapshot (`00-clean-baseline`) to practice hardening safely. |

---

## Subfolder Convention

Subfolders are created on demand when real content exists:

* `labs/`: virtual machine preparation and reproducible test environments.
* `guides/`: prerequisite guides reused across multiple articles (e.g. SSH key generation, base Docker installation).
* `scripts/`: cross-cutting diagnostic or support scripts not tied to a single article.
