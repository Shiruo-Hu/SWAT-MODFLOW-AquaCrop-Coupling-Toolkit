# SWAT-MODFLOW ↔ AquaCrop Coupling Toolkit

MATLAB workflow scripts for coupling **SWAT-MODFLOW** watershed hydrology and groundwater simulations with **AquaCrop-OS** field-scale crop water and yield modeling.

This toolkit is distilled from a research case study. It is driven by a configuration file and an HRU index table, and can be adapted to other study areas.

---

## Coupling Concept

```
┌─────────────────┐   irrigation schedule   ┌──────────────────┐
│  HRU index      │ ──────────────────────► │  SWAT-MODFLOW    │
│  (hruindex)     │                         │  (.mgt files)    │
└────────┬────────┘                         └────────┬─────────┘
         │                                            │
         │ assemble inputs                            │ swatmf_out_MF_obs
         ▼                                            ▼
┌─────────────────┐   groundwater level   ┌──────────────────┐
│  AquaCrop-OS    │ ◄──────────────────── │  nearest-well    │
│  (parallel run) │   WaterTable.txt      │  mapping         │
└─────────────────┘                       └──────────────────┘
```

**One-way coupling workflow** (implemented in this toolkit):

1. Update SWAT `.mgt` files and AquaCrop `IrrigationSchedule.txt` from `hruindex` and irrigation schedules
2. Run SWAT-MODFLOW to obtain MODFLOW observation-well head time series
3. Map well heads to weather stations via nearest-neighbor lookup and write AquaCrop `WaterTable.txt`
4. Assemble weather, crop, soil, and shared templates per HRU into `input_parallel/{HRU_ID}/`
5. Run AquaCrop-OS in parallel batch mode

---

## Directory Structure

```
SwatAquaCrop-Coupling-Toolkit/
├── README.md                 # This file
├── coupling_config.m         # Configuration (edit before use)
├── run_coupling.m            # Main entry script
├── functions/                # Core coupling functions
├── utils/                    # Optional helper tools
├── examples/                 # Sample index and irrigation data
└── templates/base/           # Shared AquaCrop templates
```

---

## Requirements

| Component | Description |
|-----------|-------------|
| MATLAB | R2019b or later (Parallel Computing Toolbox required for parallel AquaCrop runs) |
| SWAT-MODFLOW | Configured project directory and executable |
| AquaCrop-OS | MATLAB version from [aquacropos/aquacrop-matlab](https://github.com/aquacropos/aquacrop-matlab); clone or download and point `cfg.dir.aquacrop` to the directory that contains `AquaCropOS_BatchRUN.m` (typically under `AquaCropOS/Code`) |

---

## Quick Start

### 1. Edit the configuration

Edit `coupling_config.m`:

```matlab
cfg.dir.swat     = 'F:\your_project\SwatModflow';
cfg.dir.aquacrop = 'F:\your_project\AquaCrop';
cfg.sim.startDate = datetime(2012, 1, 1);
cfg.sim.endDate   = datetime(2018, 12, 31);
cfg.aquacrop.templateRoot = 'F:\your_project\InputGeneration';
```

### 2. Prepare the HRU index table

`examples/hruindex.xlsx` is provided as a sample. Minimum required columns:

| Column | Description | Example |
|--------|-------------|---------|
| `HRUGIS` | Unique HRU ID | `550001` → `000550001` |
| `Crop` | Crop / irrigation type | `Rice`, `Wheat`, `Maize` |
| `Station` | Weather station folder name (without `P` prefix) | `306-371` |
| `SOIL` | Soil parameter folder name | `YYARh` |

HRU IDs are zero-padded to 9 digits by default (`cfg.hru.idPadding = 9`) to match SWAT files such as `000550001.mgt`.

### 3. Prepare AquaCrop template directories

Under `cfg.aquacrop.templateRoot`:

```
templateRoot/
├── P306-371/      weather.txt, WaterTable.txt
├── Rice/          Crop.txt, IrrigationSchedule.txt, etc.
├── Wheat/
├── Maize/
└── YYARh/         Soil.txt, SoilProfile.txt, etc.
```

Shared templates are in `templates/base/` (Clock, CO2, FileSetup, etc.).

### 4. Prepare irrigation schedules

`examples/irrigation/*.txt` use the SWAT `.mgt` Operation Schedule format and are also used to generate AquaCrop irrigation time series.

### 5. Prepare groundwater mapping files

**weather_stations.csv** (no header): `station_id,latitude,longitude,elevation`

**gw_wells.csv** (with header): `num,name,long,lat,elev`

For each weather station, the nearest observation well is selected. Heads are read from `swatmf_out_MF_obs` and depth is computed as:

```
depth (m) = well elevation − water-table head
```

Results are written to `WaterTable.txt`.

### 6. Run

```matlab
cd('path/to/SwatAquaCrop-Coupling-Toolkit');
run_coupling
```

---

## Workflow Step Switches

Individual steps can be toggled in `coupling_config.m`:

```matlab
cfg.steps.updateSwatManagement  = true;
cfg.steps.runSwatModflow        = true;
cfg.steps.updateGroundwater     = true;
cfg.steps.prepareAquacropInputs = true;
cfg.steps.runAquacrop           = true;
```

If SWAT-MODFLOW has already finished, set `runSwatModflow` to `false` and continue from the groundwater step.

---

## Optional: Generate Weather Inputs

To compute Penman-Monteith reference evapotranspiration and generate `weather.txt` from raw daily meteorological data:

```matlab
addpath('utils');
cfg = coupling_config();
generate_weather_et0(cfg);
```

Daily T/R/W/P time series must be prepared under `templateRoot/weather/`. See comments in `utils/generate_weather_et0.m` for details.

---

## Output Locations

| Output | Path |
|--------|------|
| Updated SWAT `.mgt` | `{cfg.dir.swat}/{HRU_ID}.mgt` |
| AquaCrop inputs | `{cfg.dir.aquacrop}/input_parallel/{HRU_ID}/` |
| AquaCrop outputs | `{cfg.dir.aquacrop}/output_parallel/{HRU_ID}/` |
| Station WaterTable | `{templateRoot}/P{StationID}/WaterTable.txt` |

---

## FAQ

**Q: SWAT `.mgt` filenames do not match HRU IDs in hruindex?**  
Adjust `cfg.hru.idPadding`, or modify the formatting logic in `format_hru_id.m`.

**Q: Parallel pool was not closed?**  
Run `delete(gcp('nocreate'))` in the MATLAB command window.

**Q: How to add a new crop?**  
Add the crop name to `cfg.irrigation.crops`, create `{Crop}.txt` under `irrigation/`, and add a `{Crop}/` template folder under `templateRoot`.

**Q: AquaCrop-OS license?**  
AquaCrop-OS is developed by Tim Foster et al. (University of Manchester). Obtain the MATLAB/Octave source from the official repository [aquacropos/aquacrop-matlab](https://github.com/aquacropos/aquacrop-matlab) and comply with its Apache-2.0 license. This toolkit provides coupling scripts only and does not include AquaCrop-OS itself.

---

## Notes

- AquaCrop-OS is **not** bundled with this toolkit; download or clone from [https://github.com/aquacropos/aquacrop-matlab](https://github.com/aquacropos/aquacrop-matlab)
- `hruindex.xlsx` is provided as a format example only; create a new index table for each study area
- Coupling scripts are released under the MIT License (see `LICENSE`)
