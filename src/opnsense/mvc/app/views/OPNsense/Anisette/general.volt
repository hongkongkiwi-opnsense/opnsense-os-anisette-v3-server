<script>
    $(document).ready(function() {
        mapDataToFormUI({'frm_general_settings': '/api/anisette/general/get'}).done(function() {
            formatTokenizersUI();
            $('.selectpicker').selectpicker('refresh');
        });

        updateServiceControlUI('anisette');

        function showOutput(text) {
            $('#anisette_output').show().text(text);
        }

        $("#saveAct").click(function() {
            saveFormToEndpoint(url="/api/anisette/general/set", formid='frm_general_settings', callback_ok=function() {
                $("#saveAct_progress").addClass("fa fa-spinner fa-pulse");
                ajaxCall(url="/api/anisette/service/reconfigure", sendData={}, callback=function(data, status) {
                    updateServiceControlUI('anisette');
                    $("#saveAct_progress").removeClass("fa fa-spinner fa-pulse");
                });
            });
        });

        $("#provisionAct").click(function() {
            $("#provisionAct_progress").addClass("fa fa-spinner fa-pulse");
            ajaxCall(url="/api/anisette/service/provision", sendData={}, callback=function(data, status) {
                showOutput(data['result'] || 'No output');
                updateServiceControlUI('anisette');
                $("#provisionAct_progress").removeClass("fa fa-spinner fa-pulse");
            });
        });

        $("#logAct").click(function() {
            ajaxCall(url="/api/anisette/service/log", sendData={}, callback=function(data, status) {
                showOutput(data['log'] || 'No log output');
            });
        });
    });
</script>

<div class="content-box">
    <div class="col-md-12">
        <h4>{{ lang._('Service Status') }} <span id="service_status_container"></span></h4>
        <p>{{ lang._('The server downloads Apple libraries on first start and provisions automatically. Provisioning requires outbound HTTPS access to Apple servers.') }}</p>
    </div>
</div>

<div class="content-box" style="padding-bottom: 1.5em;">
    {{ partial("layout_partials/base_form", ['fields':generalForm,'id':'frm_general_settings']) }}
    <div class="col-md-12">
        <hr />
        <button class="btn btn-primary" id="saveAct" type="button"><b>{{ lang._('Save') }}</b> <i id="saveAct_progress"></i></button>
        <button class="btn btn-default" id="provisionAct" type="button"><b>{{ lang._('Download Libraries & Provision') }}</b> <i id="provisionAct_progress"></i></button>
        <button class="btn btn-default" id="logAct" type="button"><b>{{ lang._('Show Log') }}</b></button>
    </div>
    <div class="col-md-12">
        <pre id="anisette_output" style="display:none; max-height:360px; overflow:auto; margin-top:1em;"></pre>
    </div>
</div>
