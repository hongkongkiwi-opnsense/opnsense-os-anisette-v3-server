# Changelog

## 1.0.0 - 2026-12-17

- Initial release of `os-anisette-v3-server`.
- Native OPNsense MVC model, API, GUI (`Services → Anisette v3 Server`), ACL, configd actions, rc.d service, boot syshook, and configd template.
- Bundled native FreeBSD amd64 `anisette-v3-server` build (D + Provision, pinned upstream/Provision commits) with a FreeBSD compatibility shim for errno, stat layout, and open flags.
- Settings for enable/disable, bind address, port, WebSocket timeout, state directory, and optional built-in TLS certificate/key paths.
- One-click Apple library download and provisioning, live log viewer, and service controls.
- Added `build-freebsd.sh`, `build-pkg.sh`, `deploy.sh`, `install.sh`, `uninstall.sh`, PHP unit tests, and GitHub Actions FreeBSD packaging/release CI.
