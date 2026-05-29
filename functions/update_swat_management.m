function update_swat_management(cfg, hruTable)
%UPDATE_SWAT_MANAGEMENT  Update SWAT .mgt irrigation operation blocks by crop type

    cropSchedules = load_irrigation_schedules(cfg, 'swat');
    idCol = cfg.hru.idColumn;
    cropCol = cfg.hru.cropColumn;
    nHeader = cfg.swat.mgtHeaderLines;

    for i = 1:height(hruTable)
        cropName = char(string(hruTable.(cropCol)(i)));
        if ~isKey(cropSchedules, cropName)
            warning('HRU %s: no SWAT irrigation file for crop %s; skipped.', ...
                format_hru_id(hruTable.(idCol)(i), cfg), cropName);
            continue;
        end

        hruId = format_hru_id(hruTable.(idCol)(i), cfg);
        mgtPath = fullfile(cfg.dir.swat, [hruId, cfg.swat.mgtExtension]);

        if ~isfile(mgtPath)
            warning('SWAT management file not found: %s', mgtPath);
            continue;
        end

        headerLines = readlines(mgtPath);
        headerLines = headerLines(1:min(nHeader, numel(headerLines)));
        newContent = [headerLines; cropSchedules(cropName)];
        writelines(newContent, mgtPath);
    end

end

function schedules = load_irrigation_schedules(cfg, target)
% target: 'swat' | 'aqua'

    schedules = containers.Map('KeyType', 'char', 'ValueType', 'any');
    crops = cfg.irrigation.crops;

    for k = 1:numel(crops)
        cropName = crops{k};
        filePath = fullfile(cfg.irrigation.dir, [cropName, '.txt']);
        if ~isfile(filePath)
            continue;
        end

        lines = readlines(filePath);
        if strcmp(target, 'swat')
            trim = cfg.irrigation.swatTrim.(cropName);
            if trim(1) > 0
                lines = lines(trim(1)+1:end);
            end
            if trim(2) > 0
                lines = lines(1:end-trim(2));
            end
            schedules(cropName) = lines;
        end
    end

end
