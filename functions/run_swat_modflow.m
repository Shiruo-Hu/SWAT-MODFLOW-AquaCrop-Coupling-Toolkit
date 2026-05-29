function run_swat_modflow(cfg)
%RUN_SWAT_MODFLOW  Invoke the SWAT-MODFLOW executable

    originalDir = pwd;
    cleanup = onCleanup(@() cd(originalDir)); %#ok<NASGU>

    cd(cfg.dir.swat);
    exePath = fullfile(cfg.dir.swat, cfg.swat.exeName);

    fprintf('Running: %s\n', exePath);
    [status, cmdout] = system(['"', exePath, '"']);

    if status ~= 0
        error('SWAT-MODFLOW run failed (status=%d):\n%s', status, cmdout);
    end

    fprintf('SWAT-MODFLOW completed successfully.\n');
    if ~isempty(cmdout)
        fprintf('%s\n', cmdout);
    end

end
