%% SWAT-MODFLOW ↔ AquaCrop coupling main script
% 1. Edit paths and parameters in coupling_config.m
% 2. Run this script in MATLAB

clear; clc;

toolkitDir = fileparts(mfilename('fullpath'));
addpath(fullfile(toolkitDir, 'functions'));

cfg = coupling_config();
validate_config(cfg);

fprintf('=== SWAT-MODFLOW ↔ AquaCrop coupling workflow ===\n');
fprintf('Toolkit directory: %s\n', cfg.dir.toolkit);

hruTable = load_hru_index(cfg);
nHru = height(hruTable);
fprintf('Number of valid HRUs: %d\n', nHru);

if cfg.steps.updateSwatManagement
    fprintf('\n[1/5] Updating SWAT management files and AquaCrop irrigation schedules...\n');
    update_swat_management(cfg, hruTable);
    update_aquacrop_irrigation(cfg);
end

if cfg.steps.runSwatModflow
    fprintf('\n[2/5] Running SWAT-MODFLOW...\n');
    run_swat_modflow(cfg);
end

if cfg.steps.updateGroundwater
    fprintf('\n[3/5] Building AquaCrop groundwater inputs from SWAT-MODFLOW results...\n');
    update_groundwater_inputs(cfg);
end

if cfg.steps.prepareAquacropInputs
    fprintf('\n[4/5] Assembling parallel AquaCrop input folders...\n');
    prepare_aquacrop_inputs(cfg, hruTable);
end

if cfg.steps.runAquacrop
    fprintf('\n[5/5] Running AquaCrop-OS in parallel...\n');
    run_aquacrop_parallel(cfg, hruTable);
end

fprintf('\n=== Coupling workflow complete ===\n');
