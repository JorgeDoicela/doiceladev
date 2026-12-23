> **Language / Idioma:** **English** | [Español](../es/README.md)

# DoicelaDev — Hands-On Labs, Configurations & Scripts (English)

English tree of the companion repository for [DoicelaDev](https://doiceladev.jorgedoicela.com) by Jorge Doicela.

Everything inside `en/` — guides, configuration comments, Docker Compose labs, and script output — is written in pure English. Every publication mirrors its Spanish counterpart in [`es/`](../es/README.md) with automated technical parity verified by CI (`i18n-manifest.json`).

---

## Structure

Each module maps 1:1 to a section on the web portal:

```text
en/<module>/<article-slug>/
├── README.md        # Complete step-by-step hands-on guide (English)
├── configs/         # Production-grade config files with rich English comments
├── docker/          # Optional Docker Compose lab demos
└── scripts/         # Read-only baseline ("before"), verification ("after"), and audit scripts
```

### Modules

| Module | Folder | Web Portal | Status |
|---|---|---|---|
| Infrastructure & Cloud | [`infrastructure/`](infrastructure/README.md) | [doiceladev.jorgedoicela.com/infrastructure](https://doiceladev.jorgedoicela.com/infrastructure) | Active |
| Cybersecurity | [`cybersecurity/`](cybersecurity/README.md) | [doiceladev.jorgedoicela.com/cybersecurity](https://doiceladev.jorgedoicela.com/cybersecurity) | Coming soon |
| Tutorials | [`tutorials/`](tutorials/README.md) | [doiceladev.jorgedoicela.com/tutorials](https://doiceladev.jorgedoicela.com/tutorials) | Coming soon |
| Artificial Intelligence | [`ai/`](ai/README.md) | [doiceladev.jorgedoicela.com/ai](https://doiceladev.jorgedoicela.com/ai) | Coming soon |
| Projects | [`projects/`](projects/README.md) | [doiceladev.jorgedoicela.com/projects](https://doiceladev.jorgedoicela.com/projects) | Coming soon |
| Blog | [`blog/`](blog/README.md) | [doiceladev.jorgedoicela.com/blog](https://doiceladev.jorgedoicela.com/blog) | Coming soon |
| News | [`news/`](news/README.md) | [doiceladev.jorgedoicela.com/news](https://doiceladev.jorgedoicela.com/news) | Coming soon |
| Forum | [`forum/`](forum/README.md) | [doiceladev.jorgedoicela.com/forum](https://doiceladev.jorgedoicela.com/forum) | Coming soon |

---

## Lab Usage Guidelines

All hardening scripts and configurations are designed to be executed **step by step** on clean virtual machines (Debian 12/13 or Ubuntu 24.04 LTS) with a baseline snapshot taken before applying any changes to production servers.

* **Shared resources:** [`shared/`](shared/README.md) (lab environments, prerequisite guides, and common utilities).
* **Prepare your practice VM:** [`shared/labs/vm-debian-ubuntu.md`](shared/labs/vm-debian-ubuntu.md).
* **Report issues or contribute:** [`CONTRIBUTING.md`](CONTRIBUTING.md).

---

## License

This repository is distributed under the [MIT License](../LICENSE).
