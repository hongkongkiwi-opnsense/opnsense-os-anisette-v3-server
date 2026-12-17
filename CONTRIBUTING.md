# Contributing

1. Run PHP lint, unit tests, and shell syntax checks before opening a PR:
   ```sh
   find src tests -name '*.php' -print0 | xargs -0 -n1 php -l
   php tests/php_unit_test.php
   for f in scripts/*.sh src/etc/rc.d/os-anisette src/etc/rc.syshook.d/start/91-anisette src/opnsense/scripts/OPNsense/Anisette/*.sh; do sh -n "$f"; done
   ```
2. Keep plugin metadata, templates, and scripts compatible with OPNsense 25/26 (FreeBSD 14/15 `amd64`).
3. Do not commit private keys, certificates, `/conf/config.xml` backups, logs, or `.pkg` build artifacts (`dist/` is ignored).
4. If you change the upstream D wrapper / Provision pins, update both the port (`port/sysutils/anisette-v3-server/`) and `scripts/build-freebsd.sh`.
