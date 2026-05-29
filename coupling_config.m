function cfg = coupling_config()
%COUPLING_CONFIG  Configuration template for SWAT-MODFLOW ↔ AquaCrop coupling
%
% Edit paths and parameters for your study area, then run run_coupling in MATLAB.

    rootDir = fileparts(mfilename('fullpath'));

    %% ===== Directory paths (edit before use) =====
    cfg.dir.swat       = 'F:\path\to\SwatModflow';      % SWAT-MODFLOW project directory
    % Obtain AquaCrop-OS from https://github.com/aquacropos/aquacrop-matlab (not bundled here)
    cfg.dir.aquacrop   = 'F:\path\to\AquaCrop';         % AquaCrop-OS directory (must contain AquaCropOS_BatchRUN.m)
    cfg.dir.toolkit    = rootDir;                       % Root directory of this toolkit

    %% ===== Simulation period =====
    cfg.sim.startDate  = datetime(2012, 1, 1);
    cfg.sim.endDate    = datetime(2018, 12, 31);

    %% ===== HRU index table =====
    cfg.hru.indexFile  = fullfile(rootDir, 'examples', 'hruindex.xlsx');
    cfg.hru.idColumn   = 'HRUGIS';    % Column name for unique HRU ID
    cfg.hru.cropColumn = 'Crop';      % Column name for crop / irrigation type
    cfg.hru.stationColumn = 'Station'; % Weather / groundwater station folder name
    cfg.hru.soilColumn = 'SOIL';      % Soil parameter folder name
    cfg.hru.idPadding  = 9;           % Zero-padding width for HRU ID (e.g. 550001 -> 000550001)

    %% ===== SWAT management files =====
    cfg.swat.exeName         = 'SWAT-MODFLOW3.exe';
    cfg.swat.mgtHeaderLines  = 30;    % Number of header lines to keep in each .mgt file
    cfg.swat.mgtExtension    = '.mgt';
    cfg.swat.gwOutputFile      = 'swatmf_out_MF_obs'; % MODFLOW observation-well head output

    %% ===== Irrigation schedules =====
    cfg.irrigation.dir = fullfile(rootDir, 'examples', 'irrigation');
    cfg.irrigation.crops = {'Rice', 'Wheat', 'Maize'}; % Must match hruindex.Crop and *.txt filenames
    % Lines to skip at start/end of each crop SWAT irrigation block in txt [skipHead, skipTail]
    cfg.irrigation.swatTrim = struct('Rice', [0, 0], 'Wheat', [0, 0], 'Maize', [0, 0]);
    % Lines to skip at start/end of AquaCrop IrrigationSchedule in txt
    cfg.irrigation.aquaTrim = struct('Rice', [1, 2], 'Wheat', [1, 5], 'Maize', [1, 2]);

    %% ===== Groundwater → AquaCrop =====
    cfg.groundwater.stationFile = fullfile(rootDir, 'examples', 'weather_stations.csv');
    cfg.groundwater.wellFile    = fullfile(rootDir, 'examples', 'gw_wells.csv');
    cfg.groundwater.stationPrefix = 'P';  % Station folder prefix, e.g. P304-370

    %% ===== AquaCrop input templates =====
    % templateBase: shared base files for all HRUs (Clock, CO2, etc.)
    cfg.aquacrop.templateBase   = fullfile(rootDir, 'templates', 'base');
    % templateRoot: parent path for crop/soil/weather station subfolders (set to your InputGeneration dir)
    cfg.aquacrop.templateRoot   = 'F:\path\to\InputGeneration';
    cfg.aquacrop.inputSubdir    = 'input_parallel';
    cfg.aquacrop.outputSubdir   = 'output_parallel';
    cfg.aquacrop.parallelWorkers = 4;

    %% ===== Workflow step switches =====
    cfg.steps.updateSwatManagement   = true;
    cfg.steps.runSwatModflow         = true;
    cfg.steps.updateGroundwater      = true;
    cfg.steps.prepareAquacropInputs  = true;
    cfg.steps.runAquacrop            = true;

end
