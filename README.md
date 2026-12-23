> **English** | [Español](README.es.md)

# DoicelaDev — Hands-On Labs, Configurations & Scripts

Companion repository for [DoicelaDev](https://doiceladev.jorgedoicela.com) by Jorge Doicela.

All English guides, configuration comments, Docker Compose labs, and script output live under `en/`, mirrored 1:1 with Spanish under `es/` and verified automatically by GitHub Actions CI via [`i18n-manifest.json`](i18n-manifest.json).

---

## Featured Lab

* [Linux Firewalls: From Netfilter and UFW to Server Perimeter Security](en/infrastructure/linux-firewall-ufw-netfilter-server-security/README.md)

---

## Structure

Each module maps 1:1 to a section on the web portal:

```text
en/<module>/<article-slug>/
├── README.md        # Complete step-by-step hands-on guide (English)
├── configs/         # Production-grade config files with detailed English comments
├── docker/          # Optional Docker Compose lab demos
└── scripts/         # Read-only baseline ("before"), verification ("after"), and audit scripts
```

### Modules

| Module | Folder | Web Portal | Status |
|---|---|---|---|
| Infrastructure & Cloud | [`en/infrastructure/`](en/infrastructure/README.md) | [doiceladev.jorgedoicela.com/infrastructure](https://doiceladev.jorgedoicela.com/infrastructure) | Active |
| Cybersecurity | [`en/cybersecurity/`](en/cybersecurity/README.md) | [doiceladev.jorgedoicela.com/cybersecurity](https://doiceladev.jorgedoicela.com/cybersecurity) | Coming soon |
| Tutorials | [`en/tutorials/`](en/tutorials/README.md) | [doiceladev.jorgedoicela.com/tutorials](https://doiceladev.jorgedoicela.com/tutorials) | Coming soon |
| Artificial Intelligence | [`en/ai/`](en/ai/README.md) | [doiceladev.jorgedoicela.com/ai](https://doiceladev.jorgedoicela.com/ai) | Coming soon |
| Projects | [`en/projects/`](en/projects/README.md) | [doiceladev.jorgedoicela.com/projects](https://doiceladev.jorgedoicela.com/projects) | Coming soon |
| Blog | [`en/blog/`](en/blog/README.md) | [doiceladev.jorgedoicela.com/blog](https://doiceladev.jorgedoicela.com/blog) | Coming soon |
| News | [`en/news/`](en/news/README.md) | [doiceladev.jorgedoicela.com/news](https://doiceladev.jorgedoicela.com/news) | Coming soon |
| Forum | [`en/forum/`](en/forum/README.md) | [doiceladev.jorgedoicela.com/forum](https://doiceladev.jorgedoicela.com/forum) | Coming soon |

---

## Lab Usage Guidelines

All hardening scripts and configurations are designed to be executed **step by step** on clean virtual machines (Debian 12/13 or Ubuntu 24.04 LTS) with a baseline snapshot taken before applying any changes to production servers.

* **Shared resources:** [`en/shared/`](en/shared/README.md) (lab environments, prerequisite guides, and common utilities).
* **Prepare your practice VM:** [`en/shared/labs/vm-debian-ubuntu.md`](en/shared/labs/vm-debian-ubuntu.md).
* **Report issues or contribute:** [`CONTRIBUTING.md`](CONTRIBUTING.md).

---

## License

This repository is distributed under the [MIT License](LICENSE).
