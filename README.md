<div align="center">

# OPNsense Anisette v3 Server (`os-anisette-v3-server`)

**Native OPNsense plugin for running a self-hosted Anisette v3 server on the firewall, with a bundled FreeBSD amd64 `anisette-v3-server` binary for SideStore, LiveContainer and AltServer.**

<p>
  <a href="https://github.com/hongkongkiwi-selfhosted/opnsense-os-anisette-v3-server/actions/workflows/release.yml"><img src="https://github.com/hongkongkiwi-selfhosted/opnsense-os-anisette-v3-server/actions/workflows/release.yml/badge.svg" alt="CI Status" /></a>
  <a href="https://github.com/hongkongkiwi-selfhosted/opnsense-os-anisette-v3-server/releases/latest"><img src="https://img.shields.io/github/v/release/hongkongkiwi-selfhosted/opnsense-os-anisette-v3-server?label=release" alt="Latest Release" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-BSD--2--Clause-blue.svg" alt="License: BSD-2-Clause" /></a>
  <img src="https://img.shields.io/badge/OPNsense-25%20%2F%2026-D94F00.svg" alt="OPNsense 25 / 26" />
  <img src="https://img.shields.io/badge/FreeBSD-14%20%2F%2015%20amd64-AB2B28.svg" alt="FreeBSD 14 / 15 amd64" />
</p>

<p>
  <a href="#features">Features</a> ·
  <a href="#architecture">Architecture</a> ·
  <a href="#installation">Installation</a> ·
  <a href="#configuration">Configuration</a> ·
  <a href="#sidestore--livecontainer">SideStore Setup</a> ·
  <a href="#troubleshooting">Troubleshooting</a> ·
  <a href="#uninstall">Uninstall</a>
</p>

</div>

---

> **Release status:** The source package is version `1.0.0`; no `v*` release tag has been published yet, so the first `.pkg` release is not live in GitHub Releases or the pkg catalog. Tagging `v*` builds `os-anisette-v3-server-1.0.0.pkg` in CI, publishes the package + FreeBSD binary, and notifies `opnsense-packages` (the manifest entry is already present). Options B–D work today.

## Features

- **Native OPNsense citizen**: Lives under **Services → Anisette v3 Server**, persists settings in `/conf/config.xml`, respects RBAC ACLs (`page-services-anisette`), and registers with the OPNsense service widget.
- **Bundled native binary**: `scripts/build-freebsd.sh` builds `anisette-v3-server` (D + Provision, pinned commits) for FreeBSD amd64; `scripts/build-pkg.sh` bundles it at `/usr/local/sbin/anisette-v3-server`.
- **Zero-container deployment**: OPNsense has no Docker; this plugin runs the upstream server natively using Provision's custom ELF loader plus a FreeBSD compatibility layer for errno, `stat` layout and `open()` flags.
- **Unprivileged execution**: Runs under the dedicated `_anisette` user with `/var/db/anisette-v3` state (ADI data, Apple libraries, `device.json`) and `/var/run/anisette-v3` runtime workspace kept at `0750`.
- **Provisioning & logs in the GUI**: First start downloads the Apple Android libraries from Apple servers and provisions the device automatically; **Download Libraries & Provision** and **Show Log** buttons expose the process and `/var/log/anisette-v3.log`.
- **Optional built-in HTTPS**: Pass PEM certificate chain and private key paths to the upstream `--cert-chain` / `--private-key` flags, or reverse-proxy with OPNsense HAProxy/Nginx.
- **Simple config**: Enable/disable, bind address, port (default `6969`), WebSocket timeout, state directory, and TLS paths.

---

## Architecture

```mermaid
flowchart LR
  subgraph iphone["iPhone"]
    SS["SideStore / LiveContainer"]
  end
  subgraph fw["OPNsense (FreeBSD)"]
    PF["Firewall / VPN\n6969/tcp (LAN or TLS)"]
    SVC["os-anisette plugin\nServices → Anisette v3 Server"]
    RC["rc.d/os-anisette\nuser: _anisette"]
    BIN["anisette-v3-server\n(API + WebSocket)"]
    STATE["/var/db/anisette-v3\ndevice.json, ADI data, lib/*.so"]
  end
  APPLE["Apple servers\n(gsa.apple.com, apps.mzstatic.com)"]

  SS -->|Anisette v1/v3 requests| PF --> BIN
  SVC -->|configd template + actions| RC --> BIN
  BIN --> STATE
  BIN -->|provisioning + OTP| APPLE
  BIN -->|X-Apple-I-MD* headers| SS
```

`anisette-v3-server` downloads `libCoreADI.so` and `libstoreservicescore.so` from the Apple Music APK on first start, provisions the emulated device once, and then answers Anisette v1 and v3 requests from SideStore/AltServer clients.

---

## Why upstream D server, not a Rust rewrite?

The upstream HTTP/WebSocket handler (`source/app.d`) is a thin wrapper around Apple's closed-source Android libraries. The hard dependency is `libCoreADI.so` + `libstoreservicescore.so` (loaded via Provision's custom ELF loader), not the wrapper language. A Rust port of the wrapper would keep the same proprietary binaries and ABI; a pure-Rust rewrite of the ADI/provisioning protocol would be a large reverse-engineering project that breaks on Apple updates. The useful porting work for OPNsense is the FreeBSD compatibility shim and packaging, which this repo provides.

---

## Repository Layout

```
Makefile                  plugin metadata (PLUGIN_NAME=anisette-v3-server -> os-anisette-v3-server)
src/                      OPNsense plugin tree (model, controllers, views, templates, rc.d, syshook, scripts)
port/sysutils/anisette-v3-server/
                          FreeBSD port skeleton + Provision compat patches used by build-freebsd.sh
scripts/build-freebsd.sh  build native FreeBSD amd64 anisette-v3-server (CI: vmactions/freebsd-vm)
scripts/build-pkg.sh      native FreeBSD .pkg with bundled binary
scripts/install.sh        1-line installer
scripts/deploy.sh         SSH deploy from macOS/Linux
scripts/uninstall.sh      clean removal (--purge removes state/logs)
examples/servers.json     SideStore custom anisette server list example
tests/php_unit_test.php   plugin structure/metadata unit tests
.github/workflows/        test + FreeBSD build + release on tags
```

The plugin `Makefile` follows the `Mk/plugins.mk` layout for source-tree builds; everyday distribution is the self-built `.pkg`, which bundles the native binary.

---

## Installation

### Option A — Install `.pkg` from GitHub Releases *(after first `v*` tag)*

Once the first `v*` release is tagged, download `os-anisette-v3-server-<version>.pkg` from [Releases](https://github.com/hongkongkiwi-selfhosted/opnsense-os-anisette-v3-server/releases/latest) and install on OPNsense:

```sh
pkg add -f os-anisette-v3-server-1.0.0.pkg
```

It is also registered in the [`opnsense-packages`](https://github.com/hongkongkiwi-selfhosted/opnsense-packages) manifest; after the first `v*` release and catalog rebuild:

```sh
fetch -o /tmp/bootstrap.sh https://github.com/hongkongkiwi-selfhosted/opnsense-packages/releases/latest/download/bootstrap.sh && sh /tmp/bootstrap.sh
pkg install os-anisette-v3-server
```

The package bundles `/usr/local/sbin/anisette-v3-server`, the plugin tree, the `_anisette` user/directories, and plugin registration hooks.

### Option B — 1-Line Installer on OPNsense

```sh
fetch -o - https://raw.githubusercontent.com/hongkongkiwi-selfhosted/opnsense-os-anisette-v3-server/main/scripts/install.sh | sh
```

### Option C — Deploy over SSH from macOS / Linux

```sh
sh scripts/deploy.sh root@192.168.30.1
```

Build the binary first with `scripts/build-freebsd.sh` on FreeBSD/CI (or install the release `.pkg`), or let `deploy.sh` keep an existing `/usr/local/sbin/anisette-v3-server` on the target.

### Option D — Build `.pkg` on FreeBSD / OPNsense

```sh
sh scripts/build-freebsd.sh
# emits dist/anisette-v3-server-freebsd-amd64
sh scripts/build-pkg.sh
# emits dist/os-anisette-v3-server-1.0.0.pkg
```

`build-freebsd.sh` needs FreeBSD (or the CI FreeBSD 14.2 VM) because it uses `ldc2` + `dub` and Provision's FreeBSD compat patches. The port in `port/sysutils/anisette-v3-server/` can also be copied into a FreeBSD ports tree and built with `make package`.

### Ports route (optional)

If submitting through the official `opnsense/plugins` tree, copy this repo to `plugins/sysutils/anisette-v3-server/` and run `make package`. The release `.pkg` generated by `scripts/build-pkg.sh` is the primary distribution for the community catalog.

---

## Configuration

Open **Services → Anisette v3 Server** in OPNsense:

| Field | Default | Notes |
| :--- | :--- | :--- |
| **Enabled** | off | Enable the service after configuring and saving. |
| **Listen Address** | `0.0.0.0` | Bind to a specific LAN IP to reduce exposure. |
| **Listen Port** | `6969` | SideStore's conventional Anisette port. |
| **Request Timeout (ms)** | `3000` | WebSocket provisioning timeout; 100–60000 ms. |
| **State Directory** | `/var/db/anisette-v3` | Holds Apple libraries, `device.json`, provisioning data. |
| **TLS Certificate Chain** | empty | Optional absolute PEM path readable by `_anisette`. |
| **TLS Private Key** | empty | Optional absolute PEM path; both TLS fields must be set. |

Click **Save** to regenerate `/etc/rc.conf.d/osanisette` and restart the service. On first start the server downloads Apple libraries and provisions the device; this requires outbound HTTPS/DNS from OPNsense. **Download Libraries & Provision** runs that initialisation synchronously and shows its output; **Show Log** tails the service log.

### Firewall & access

The server has **no authentication**. By default OPNsense's LAN rule allows LAN clients to reach firewall services, so an iPhone on the LAN can use `http://<opnsense-lan-ip>:6969`. For remote access use a VPN (for example WireGuard) or add a firewall rule to the listen port; avoid a public WAN port-forward unless you have deliberately added TLS and restricted access.

```sh
# Self-test from a LAN client
curl -s http://<opnsense-lan-ip>:6969/v3/client_info
curl -s http://<opnsense-lan-ip>:6969/
```

### HTTPS (optional)

Either set **TLS Certificate Chain** + **TLS Private Key** to PEM paths readable by `_anisette`, or terminate TLS with the existing `os-haproxy` / `os-nginx` plugin and proxy to `127.0.0.1:6969`. If using OPNsense's certificate manager, export/copy the pair to a path under `/var/db/anisette-v3/tls/` owned by `_anisette`.

---

## SideStore / LiveContainer

Anisette data is the spoofed Mac identity SideStore needs when talking to Apple for app installation and refresh. SideStore still signs apps, installs them and performs refreshes on the iPhone; LiveContainer runs inside SideStore. This package hosts the Anisette endpoint; it does not sign IPAs or push builds to the device.

Since SideStore 0.5.8, custom Anisette servers are selected through a server-list JSON URL. Host a file like `examples/servers.json` somewhere the iPhone can reach (GitHub Pages or an existing web server) and set:

```json
{
  "servers": [
    {
      "name": "opnsense-anisette",
      "address": "https://firewall.example.com:6969"
    }
  ]
}
```

Then open **SideStore → Settings → Anisette Servers**, set the list URL to your `servers.json`, tap **Refresh Servers**, and select the OPNsense server. Use `https://...` with built-in TLS or a reverse proxy, or `http://<opnsense-lan-ip>:6969` for a LAN-only plain HTTP setup if your SideStore version accepts it. Keep the official list entries too if desired.

---

## Troubleshooting

- **Service starts then exits:** click **Show Log** or run `configctl anisette log`. Common causes: port already in use, TLS pair mismatch/unreadable files, or failed Apple library download.
- **Library download fails:** confirm OPNsense DNS and outbound HTTPS to `apps.mzstatic.com`; retry **Download Libraries & Provision**.
- **Permission errors:** `prepare.sh` creates `_anisette` and owns `/var/db/anisette-v3`, `/var/run/anisette-v3`. After changing the state directory, save the settings again so it re-applies ownership.
- **SideStore cannot reach the server:** test with `curl` from the same network, check the firewall rule and bind address, and verify the `address` in `servers.json` has no trailing path or typo.
- **Provisioning errors from Apple:** use a secondary Apple account as recommended by the Provision project; repeated provisioning on one account can trigger Apple's protections.
- **Reset device/provisioning data:** stop the service, remove `/var/db/anisette-v3/device.json` and the ADI files (or run `scripts/uninstall.sh --purge`), then re-provision. Rotating this data changes the emulated device identity.

---

## Development

```sh
# PHP syntax & unit tests
find src tests -name '*.php' -print0 | xargs -0 -n1 php -l
php tests/php_unit_test.php

# Shell syntax
for f in scripts/*.sh src/etc/rc.d/os-anisette src/etc/rc.syshook.d/start/91-anisette src/opnsense/scripts/OPNsense/Anisette/*.sh; do sh -n "$f"; done

# Build native FreeBSD binary + package (FreeBSD/CI)
sh scripts/build-freebsd.sh
sh scripts/build-pkg.sh
```

The plugin's model fields live in `src/opnsense/mvc/app/models/OPNsense/Anisette/General.xml`; the configd template is `src/opnsense/service/templates/OPNsense/Anisette/osanisette`. Keep `port/sysutils/anisette-v3-server/files/` as the single source of truth for the FreeBSD compatibility patches shared by the port and `scripts/build-freebsd.sh`.

---

## Uninstall

```sh
sh scripts/uninstall.sh          # removes plugin & binary, keeps /var/db/anisette-v3
sh scripts/uninstall.sh --purge  # also removes state, runtime and log
```

For the `.pkg` install, use `pkg delete os-anisette-v3-server` (and remove `/var/db/anisette-v3` manually if you want a full purge).

---

## TrueNAS / Docker

Also packaged as a TrueNAS SCALE app in [`truenas-packages`](https://github.com/hongkongkiwi-selfhosted/truenas-packages/tree/main/apps/anisette-v3-server), using the upstream `dadoum/anisette-v3-server` image.

## Related OPNsense Plugins

- **[`os-rustdesk-server`](https://github.com/hongkongkiwi-selfhosted/opnsense-os-rustdesk-server)** — Self-hosted RustDesk ID/rendezvous (`hbbs`) & relay (`hbbr`) server.
- **[`os-proxycheap`](https://github.com/hongkongkiwi-selfhosted/opnsense-os-proxycheap)** — Proxy-Cheap account sync, WAN whitelisting and PF + Xray-core policy routing.
- **[`os-stealth-tunnels`](https://github.com/hongkongkiwi-selfhosted/opnsense-os-stealth-tunnels)** — VLESS+Reality, Hysteria2, AmneziaWG, residential exit nodes.
- **[`os-turn`](https://github.com/hongkongkiwi-selfhosted/opnsense-os-turn)** — Authenticated STUN/TURN server for WebRTC signalling.
- **[`os-unifi-frontend`](https://github.com/hongkongkiwi-selfhosted/opnsense-os-unifi-frontend)** — UniFi controller frontend with embedded console and MCP server.

## Credits

- Upstream server: [Dadoum/anisette-v3-server](https://github.com/Dadoum/anisette-v3-server) and [Dadoum/Provision](https://github.com/Dadoum/Provision).
- FreeBSD compat layer and OPNsense packaging: this repository.

## License

BSD-2-Clause — see [LICENSE](LICENSE).
