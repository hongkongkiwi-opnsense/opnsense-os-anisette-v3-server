## Summary

-

## Verification

- [ ] `find src tests -name '*.php' -print0 | xargs -0 -n1 php -l`
- [ ] `php tests/php_unit_test.php`
- [ ] `for f in scripts/*.sh src/etc/rc.d/os-anisette src/etc/rc.syshook.d/start/91-anisette src/opnsense/scripts/OPNsense/Anisette/*.sh; do sh -n "$f"; done`
- [ ] Tested on OPNsense (if applicable)
