# Security Policy

## Reporting a Vulnerability

Please report security issues privately via GitHub Security Advisories at
https://github.com/hongkongkiwi-selfhosted/opnsense-os-anisette-v3-server/security/advisories.

## Security Notes

- The Anisette v3 server endpoint has no authentication. Keep it on a trusted LAN or reach it over VPN; if it must be reachable remotely, use TLS and restrict access at the firewall.
- The server downloads proprietary Apple Music Android libraries from Apple servers on first start and loads them in-process. Only run it on a firewall you trust, with outbound HTTPS/DNS allowed and the state directory readable only by `_anisette`.
- ADI/provisioning data in `/var/db/anisette-v3` identifies the emulated device. Back it up privately, never commit it, and use a secondary Apple account as recommended by the Provision project.
- The service runs as the unprivileged `_anisette` user; `scripts/prepare.sh` enforces ownership and 0750 permissions on state/runtime directories.
