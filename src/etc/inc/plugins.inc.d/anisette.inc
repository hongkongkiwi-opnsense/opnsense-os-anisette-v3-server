<?php

function anisette_enabled()
{
    $model = new \OPNsense\Anisette\General();
    return (string)$model->enabled === '1';
}

function anisette_services()
{
    $services = [];

    if (!anisette_enabled()) {
        return $services;
    }

    $services[] = [
        'description' => gettext('Anisette v3 Server'),
        'id' => 'anisette',
        'configd' => [
            'restart' => ['anisette restart'],
            'start' => ['anisette start'],
            'stop' => ['anisette stop'],
            'status' => ['anisette status'],
        ],
        'name' => 'anisette',
        'pidfile' => '/var/run/anisette-v3.pid',
    ];

    return $services;
}
