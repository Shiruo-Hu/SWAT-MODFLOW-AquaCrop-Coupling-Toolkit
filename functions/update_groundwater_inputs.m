function update_groundwater_inputs(cfg)
%UPDATE_GROUNDWATER_INPUTS  Convert SWAT-MODFLOW well heads to AquaCrop WaterTable.txt

    stations = readtable(cfg.groundwater.stationFile, 'ReadVariableNames', false);
    stations.Properties.VariableNames = {'StationID', 'Latitude', 'Longitude', 'Altitude'};
    wells = readtable(cfg.groundwater.wellFile);

    gwPath = fullfile(cfg.dir.swat, cfg.swat.gwOutputFile);
    assert(isfile(gwPath), 'Groundwater output file not found: %s', gwPath);

    gwImport = importdata(gwPath);
    if isstruct(gwImport) && isfield(gwImport, 'data')
        gwData = gwImport.data;
    else
        gwData = gwImport;
    end

    dates = (cfg.sim.startDate:caldays(1):cfg.sim.endDate).';
    dateStrings = datestr(dates, 'dd/mm/yyyy');
    nDays = numel(dates);

    wellNum = wells{:, 1};
    wellLon = wells{:, 3};
    wellLat = wells{:, 4};
    wellElev = wells{:, 5};
    wellCoords = [wellLat, wellLon];

    prefix = cfg.groundwater.stationPrefix;
    templateRoot = cfg.aquacrop.templateRoot;

    for row = 1:height(stations)
        stationId = char(string(stations.StationID(row)));
        stationFolder = [prefix, stationId];
        latitude = stations.Latitude(row);
        longitude = stations.Longitude(row);

        distances = pdist2([latitude, longitude], wellCoords);
        [~, nearestIdx] = min(distances);
        wellId = wellNum(nearestIdx);
        elevation = wellElev(wellId);

        outPath = fullfile(templateRoot, stationFolder, 'WaterTable.txt');
        if ~exist(fileparts(outPath), 'dir')
            mkdir(fileparts(outPath));
        end

        depth = elevation - gwData(:, nearestIdx);
        fileID = fopen(outPath, 'w');
        fprintf(fileID, '%% ----------------- Groundwater table for AquaCropOS ------------------ %%\n');
        fprintf(fileID, 'Y           : Water table considered (Y or N)\n');
        fprintf(fileID, 'Variable    : Water table input data (''Constant'' or ''Variable'')\n');
        fprintf(fileID, '%% -------------------- Water table observations (m) ------------------- %%\n');
        fprintf(fileID, 'Date(dd/mm/yyyy)    Depth(m)\n');

        nWrite = min(nDays, numel(depth));
        for i = 1:nWrite
            fprintf(fileID, '%s     %.4f\n', dateStrings(i, :), depth(i));
        end
        fclose(fileID);

        fprintf('  Station %s → nearest observation well #%d\n', stationFolder, wellId);
    end

end
