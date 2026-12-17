# AGENTS.md — OPNsense Anisette v3 Server (`os-anisette-v3-server`)

## Architecture
- **OPNsense MVC Plugin (`src/opnsense/mvc/`):** PHP 8 + Volt + XML models under `OPNsense\Anisette` (`General` settings), RBAC ACL `page-services-anisette`, and a single **Services → Anisette v3 Server** page with status, provisioning, and log controls.
- **Native binary:** `anisette-v3-server` (D + Provision) is built for FreeBSD amd64 by `scripts/build-freebsd.sh` using the upstream D wrapper, pinned Provision commit, and the FreeBSD compat patches in `port/sysutils/anisette-v3-server/files/`. `scripts/build-pkg.sh` bundles it at `/usr/local/sbin/anisette-v3-server`.
- **Runtime:** `rc.d` script `/usr/local/etc/rc.d/os-anisette` runs the daemon as `_anisette` through `daemon(8)`, with config in `/etc/rc.conf.d/osanisette` rendered by configd template `OPNsense/Anisette`.
- **State and logs:** `/var/db/anisette-v3` (Apple libraries, `device.json`, provisioning data), `/var/run/anisette-v3` (runtime provisioning workspace), `/var/log/anisette-v3.log`.

## Commands
```sh
# PHP syntax & unit tests
find src tests -name '*.php' -print0 | xargs -0 -n1 php -l
php tests/php_unit_test.php

# Shell syntax
for f in scripts/*.sh src/etc/rc.d/os-anisette src/etc/rc.syshook.d/start/91-anisette src/opnsense/scripts/OPNsense/Anisette/*.sh; do sh -n "$f"; done

# Build FreeBSD binary (requires FreeBSD/OPNsense or CI vmactions/freebsd-vm)
sh scripts/build-freebsd.sh

# Build native FreeBSD .pkg (stages src + bundled binary)
sh scripts/build-pkg.sh

# Deploy to OPNsense over SSH
sh scripts/deploy.sh root@192.168.30.1
```

## Non-Obvious Invariants
- **Bundled binary is built, never committed:** `dist/` is ignored; CI builds on FreeBSD 14.2 and attaches the binary + `.pkg` to tagged releases.
- **FreeBSD compat layer:** The port patches Provision's ELF loader (`freebsd.d`, `symbols.d`, `androidlibrary.d`). Keep `port/sysutils/anisette-v3-server/files/` as the single source of truth used by both the port and `scripts/build-freebsd.sh`.
- **Unprivileged execution:** The service runs as `_anisette`; state/runtime directories must stay owned by `_anisette` and not world-readable (ADI data is account-sensitive).
- **Unauthenticated endpoint:** The server has no auth. Prefer LAN/VPN access; use the built-in TLS options or an existing reverse proxy for HTTPS. Do not enable WAN port-forwards by default.
- **No secrets in logs/config artifacts:** Do not commit config backups, keys, certs, `.pkg` outputs, or logs.
