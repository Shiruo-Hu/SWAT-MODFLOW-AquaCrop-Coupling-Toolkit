function update_aquacrop_irrigation(cfg)
%UPDATE_AQUACROP_IRRIGATION  Generate AquaCrop IrrigationSchedule.txt for each crop

    crops = cfg.irrigation.crops;
    startYear = year(cfg.sim.startDate);
    endYear = year(cfg.sim.endDate);

    for k = 1:numel(crops)
        cropName = crops{k};
        srcFile = fullfile(cfg.irrigation.dir, [cropName, '.txt']);
        if ~isfile(srcFile)
            warning('Irrigation source file not found: %s', srcFile);
            continue;
        end

        data = readmatrix(srcFile);
        trim = cfg.irrigation.aquaTrim.(cropName);
        data = data(trim(1)+1:end-trim(2), :);

        months = data(:, 1);
        days = data(:, 2);
        irrigation = data(:, 5);

        outDir = fullfile(cfg.aquacrop.templateRoot, cropName);
        if ~exist(outDir, 'dir')
            mkdir(outDir);
        end

        outFile = fullfile(outDir, 'IrrigationSchedule.txt');
        fileID = fopen(outFile, 'w');
        fprintf(fileID, '%% ----------- Irrigation schedule time-series for AquaCropOS ---------- %%\n');
        fprintf(fileID, 'Day     Month     Year     Irrigation(mm)\n');

        for yr = startYear:endYear
            for j = 1:numel(days)
                fprintf(fileID, '%02d     %02d    %04d     %.2f\n', ...
                    days(j), months(j), yr, irrigation(j));
            end
        end
        fclose(fileID);
    end

end
