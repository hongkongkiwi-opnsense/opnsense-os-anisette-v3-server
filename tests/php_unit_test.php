<?php
declare(strict_types=1);

function assertTrue(bool $cond, string $msg): void
{
    if (!$cond) {
        fwrite(STDERR, "FAIL: {$msg}\n");
        exit(1);
    }
}

$root = dirname(__DIR__);

// 1. Model definition: required fields and defaults
$modelPath = $root . '/src/opnsense/mvc/app/models/OPNsense/Anisette/General.xml';
$model = simplexml_load_file($modelPath);
assertTrue($model !== false, 'General.xml parses');
assertTrue((string)$model->mount === '//OPNsense/Anisette', 'model mount path');
foreach (['enabled', 'listenaddress', 'port', 'timeout', 'statedir', 'tlscert', 'tlskey'] as $field) {
    assertTrue(isset($model->items->$field), "model field exists: {$field}");
}
assertTrue((string)$model->items->enabled->Default === '0', 'enabled defaults to off');
assertTrue((string)$model->items->listenaddress->Default === '0.0.0.0', 'listen address default');
assertTrue((string)$model->items->port->Default === '6969', 'port default');
assertTrue((string)$model->items->timeout->Default === '3000', 'timeout default');
assertTrue((string)$model->items->statedir->Default === '/var/db/anisette-v3', 'state dir default');

// 2. Form field ids match model fields
$formPath = $root . '/src/opnsense/mvc/app/controllers/OPNsense/Anisette/forms/general.xml';
$form = simplexml_load_file($formPath);
assertTrue($form !== false, 'general.xml form parses');
$formIds = [];
foreach ($form->field as $field) {
    $formIds[] = (string)$field->id;
}
foreach (['general.enabled', 'general.listenaddress', 'general.port', 'general.timeout', 'general.statedir', 'general.tlscert', 'general.tlskey'] as $id) {
    assertTrue(in_array($id, $formIds, true), "form field exists: {$id}");
}

// 3. Menu, ACL and service metadata
$menu = simplexml_load_file($root . '/src/opnsense/mvc/app/models/OPNsense/Anisette/Menu/Menu.xml');
assertTrue($menu !== false && (string)$menu->Services->Anisette['url'] === '/ui/anisette/general/index', 'menu URL');
$acl = simplexml_load_file($root . '/src/opnsense/mvc/app/models/OPNsense/Anisette/ACL/ACL.xml');
assertTrue($acl !== false, 'ACL parses');
$patterns = [];
foreach ($acl->{'page-services-anisette'}->patterns->pattern as $p) {
    $patterns[] = (string)$p;
}
assertTrue(in_array('ui/anisette/*', $patterns, true), 'ACL ui pattern');
assertTrue(in_array('api/anisette/*', $patterns, true), 'ACL api pattern');

// 4. Template target and rc.conf variable names
$targets = file_get_contents($root . '/src/opnsense/service/templates/OPNsense/Anisette/+TARGETS');
assertTrue(str_contains($targets, 'osanisette:/etc/rc.conf.d/osanisette'), 'template target maps osanisette rc.conf');
$template = file_get_contents($root . '/src/opnsense/service/templates/OPNsense/Anisette/osanisette');
foreach (['osanisette_enable', 'osanisette_host', 'osanisette_port', 'osanisette_timeout', 'osanisette_path', 'osanisette_tls_cert', 'osanisette_tls_key'] as $var) {
    assertTrue(str_contains($template, $var), "template emits {$var}");
}
$actions = file_get_contents($root . '/src/opnsense/service/conf/actions.d/actions_anisette.conf');
foreach (['[start]', '[stop]', '[restart]', '[reload]', '[status]', '[provision]', '[log]'] as $action) {
    assertTrue(str_contains($actions, $action), "configd action {$action}");
}

// 5. Plugin version metadata
$versionRaw = file_get_contents($root . '/src/opnsense/version/anisette-v3-server');
$version = json_decode($versionRaw, true);
assertTrue(is_array($version), 'version file is valid JSON');
assertTrue(($version['product_id'] ?? '') === 'os-anisette-v3-server', 'version product_id');
assertTrue(preg_match('/^PLUGIN_NAME=\s+anisette-v3-server\b/m', (string)file_get_contents($root . '/Makefile')) === 1, 'Makefile plugin name');
assertTrue(str_contains((string)file_get_contents($root . '/Makefile'), 'PLUGIN_VERSION=		' . $version['product_version']), 'Makefile/version file version match');

// 6. Required plugin files and type hints
$required = [
    'src/etc/rc.d/os-anisette',
    'src/etc/rc.syshook.d/start/91-anisette',
    'src/etc/inc/plugins.inc.d/anisette.inc',
    'src/opnsense/scripts/OPNsense/Anisette/prepare.sh',
    'src/opnsense/scripts/OPNsense/Anisette/run.sh',
    'src/opnsense/scripts/OPNsense/Anisette/provision.sh',
    'src/opnsense/scripts/OPNsense/Anisette/log.sh',
    'src/opnsense/mvc/app/controllers/OPNsense/Anisette/GeneralController.php',
    'src/opnsense/mvc/app/controllers/OPNsense/Anisette/Api/GeneralController.php',
    'src/opnsense/mvc/app/controllers/OPNsense/Anisette/Api/ServiceController.php',
    'src/opnsense/mvc/app/views/OPNsense/Anisette/general.volt',
    'scripts/build-freebsd.sh',
    'scripts/build-pkg.sh',
    'scripts/install.sh',
    'scripts/uninstall.sh',
    'scripts/deploy.sh',
];
foreach ($required as $file) {
    assertTrue(is_file($root . '/' . $file), "required file exists: {$file}");
}

$svc = file_get_contents($root . '/src/opnsense/mvc/app/controllers/OPNsense/Anisette/Api/ServiceController.php');
assertTrue(str_contains($svc, "internalServiceName = 'anisette'"), 'service controller name');
assertTrue(str_contains($svc, "internalServiceTemplate = 'OPNsense/Anisette'"), 'service controller template');

$pkg = file_get_contents($root . '/scripts/build-pkg.sh');
assertTrue(str_contains($pkg, 'name: "os-anisette-v3-server"'), 'build-pkg package name');

echo "OK: all os-anisette-v3-server unit tests passed.\n";
