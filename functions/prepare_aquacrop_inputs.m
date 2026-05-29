function prepare_aquacrop_inputs(cfg, hruTable)
%PREPARE_AQUACROP_INPUTS  Assemble an AquaCrop input folder for each HRU

    inputRoot = fullfile(cfg.dir.aquacrop, cfg.aquacrop.inputSubdir);
    if ~exist(inputRoot, 'dir')
        mkdir(inputRoot);
    end

    idCol = cfg.hru.idColumn;
    stationCol = cfg.hru.stationColumn;
    cropCol = cfg.hru.cropColumn;
    soilCol = cfg.hru.soilColumn;

    baseTemplate = cfg.aquacrop.templateBase;
    templateRoot = cfg.aquacrop.templateRoot;

    for i = 1:height(hruTable)
        hruId = format_hru_id(hruTable.(idCol)(i), cfg);
        folderPath = fullfile(inputRoot, hruId);

        recreate_dir(folderPath);
        copy_template_files(baseTemplate, folderPath);

        station = char(string(hruTable.(stationCol)(i)));
        crop = char(string(hruTable.(cropCol)(i)));
        soil = char(string(hruTable.(soilCol)(i)));

        copy_template_files(fullfile(templateRoot, station), folderPath);
        copy_template_files(fullfile(templateRoot, crop), folderPath);
        copy_template_files(fullfile(templateRoot, soil), folderPath);
    end

    fprintf('  Created %d AquaCrop input directories.\n', height(hruTable));

end

function recreate_dir(folderPath)
    if exist(folderPath, 'dir')
        rmdir(folderPath, 's');
    end
    mkdir(folderPath);
end

function copy_template_files(srcDir, destDir)
    if ~exist(srcDir, 'dir')
        return;
    end
    copyfile(fullfile(srcDir, '*'), destDir);
end
