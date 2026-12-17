<?php

namespace OPNsense\Anisette\Api;

use OPNsense\Base\ApiMutableServiceControllerBase;
use OPNsense\Core\Backend;

class ServiceController extends ApiMutableServiceControllerBase
{
    protected static $internalServiceClass = '\OPNsense\Anisette\General';
    protected static $internalServiceEnabled = 'enabled';
    protected static $internalServiceTemplate = 'OPNsense/Anisette';
    protected static $internalServiceName = 'anisette';

    public function provisionAction()
    {
        $result = ['result' => 'failed'];
        if ($this->request->isPost()) {
            $backend = new Backend();
            $backend->configdpRun('template reload', ['OPNsense/Anisette']);
            $result['result'] = trim($backend->configdRun('anisette provision'));
        }
        return $result;
    }

    public function logAction()
    {
        $backend = new Backend();
        return ['log' => $backend->configdRun('anisette log')];
    }
}
