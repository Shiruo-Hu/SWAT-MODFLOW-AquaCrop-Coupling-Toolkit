function run_aquacrop_parallel(cfg, hruTable)
%RUN_AQUACROP_PARALLEL  Run AquaCrop-OS parallel batch simulations

    aquaDir = cfg.dir.aquacrop;
    addpath(aquaDir);

    inputRoot = fullfile(aquaDir, cfg.aquacrop.inputSubdir);
    outputRoot = fullfile(aquaDir, cfg.aquacrop.outputSubdir);
    idCol = cfg.hru.idColumn;
    nSims = height(hruTable);

    DirIn = cell(nSims, 1);
    DirOut = cell(nSims, 1);

    for ii = 1:nSims
        folderName = format_hru_id(hruTable.(idCol)(ii), cfg);
        DirIn{ii} = fullfile(inputRoot, folderName);
        DirOut{ii} = fullfile(outputRoot, folderName);
        recreate_dir(DirOut{ii});
    end

    nCPU = cfg.aquacrop.parallelWorkers;
    poolobj = gcp('nocreate');
    if isempty(poolobj)
        poolobj = parpool('local', nCPU);
        closePool = true;
    else
        closePool = false;
    end

    try
        parfor ii = 1:nSims
            AquaCropOS_BatchRUN(DirIn(ii), DirOut(ii));
        end
    catch ME
        if closePool
            delete(poolobj);
        end
        rethrow(ME);
    end

    if closePool
        delete(poolobj);
    end

    fprintf('  Completed %d AquaCrop simulations.\n', nSims);

end

function recreate_dir(folderPath)
    if exist(folderPath, 'dir')
        rmdir(folderPath, 's');
    end
    mkdir(folderPath);
end
