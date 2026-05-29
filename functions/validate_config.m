function validate_config(cfg)
%VALIDATE_CONFIG  Check that required paths and files exist

    requiredFields = {'dir', 'sim', 'hru', 'swat', 'irrigation', 'groundwater', 'aquacrop', 'steps'};
    for i = 1:numel(requiredFields)
        assert(isfield(cfg, requiredFields{i}), 'coupling_config missing field: %s', requiredFields{i});
    end

    assert(exist(cfg.hru.indexFile, 'file') == 2, ...
        'HRU index file not found: %s', cfg.hru.indexFile);

    if cfg.steps.runSwatModflow
        exePath = fullfile(cfg.dir.swat, cfg.swat.exeName);
        assert(exist(cfg.dir.swat, 'dir') == 7, 'SWAT directory does not exist: %s', cfg.dir.swat);
        assert(exist(exePath, 'file') == 2, 'SWAT executable not found: %s', exePath);
    end

    if cfg.steps.updateGroundwater && cfg.steps.runSwatModflow == false
        gwPath = fullfile(cfg.dir.swat, cfg.swat.gwOutputFile);
        assert(exist(gwPath, 'file') == 2, 'Groundwater output not found: %s', gwPath);
    end

    if cfg.steps.runAquacrop
        assert(exist(cfg.dir.aquacrop, 'dir') == 7, 'AquaCrop directory does not exist: %s', cfg.dir.aquacrop);
        assert(exist(fullfile(cfg.dir.aquacrop, 'AquaCropOS_BatchRUN.m'), 'file') == 2, ...
            'AquaCrop directory must contain AquaCropOS_BatchRUN.m');
    end

    if cfg.steps.updateGroundwater
        assert(exist(cfg.groundwater.stationFile, 'file') == 2, ...
            'Weather station file not found: %s', cfg.groundwater.stationFile);
        assert(exist(cfg.groundwater.wellFile, 'file') == 2, ...
            'Observation-well index file not found: %s', cfg.groundwater.wellFile);
    end

end
