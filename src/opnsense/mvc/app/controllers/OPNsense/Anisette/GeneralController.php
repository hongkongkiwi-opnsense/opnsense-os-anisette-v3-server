<?php

namespace OPNsense\Anisette;

use OPNsense\Base\IndexController;

class GeneralController extends IndexController
{
    public function indexAction()
    {
        $this->view->pick('OPNsense/Anisette/general');
        $this->view->generalForm = $this->getForm('general');
    }
}
