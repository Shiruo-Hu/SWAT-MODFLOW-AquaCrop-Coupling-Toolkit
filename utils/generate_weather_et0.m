function generate_weather_et0(cfg)
%GENERATE_WEATHER_ET0  (Optional) Build AquaCrop weather.txt from raw meteorological data
%
% Required inputs:
%   - cfg.groundwater.stationFile  station list
%   - Daily time series under templates/weather/:
%       T{StationID}.txt  max/min temperature (comma-separated)
%       R{StationID}.txt  relative humidity
%       W{StationID}.txt  wind speed
%       P{StationID}.txt  precipitation
%   - templates/weather/dayOfYear.txt  day-of-year / 365 for the simulation period

    weatherDir = fullfile(cfg.aquacrop.templateRoot, 'weather');
    stations = readtable(cfg.groundwater.stationFile, 'ReadVariableNames', false);
    stations.Properties.VariableNames = {'StationID', 'Latitude', 'Longitude', 'Altitude'};

    allDates = cfg.sim.startDate:cfg.sim.endDate;
    days = day(allDates);
    months = month(allDates);
    years = year(allDates);
    prefix = cfg.groundwater.stationPrefix;

    for row = 1:height(stations)
        stationId = char(string(stations.StationID(row)));
        stationFolder = [prefix, stationId];
        altitude = stations.Altitude(row);
        latitude = stations.Latitude(row);

        [Tmin, Tmax, Prcp, ET0] = compute_penman_monteith(stationId, altitude, latitude, ...
            allDates, weatherDir);

        outDir = fullfile(cfg.aquacrop.templateRoot, stationFolder);
        if ~exist(outDir, 'dir')
            mkdir(outDir);
        end

        filePath = fullfile(outDir, 'weather.txt');
        fileID = fopen(filePath, 'w');
        fprintf(fileID, 'Day Month Year Tmin(C) Tmax(C) Prcp(mm) Et0(mm)\n');
        for i = 1:numel(allDates)
            fprintf(fileID, '%02d %02d %04d %.2f %.2f %.2f %.2f\n', ...
                days(i), months(i), years(i), Tmin(i), Tmax(i), Prcp(i), ET0(i));
        end
        fclose(fileID);
    end

end

function [Tmin, Tmax, Prcp, ET0] = compute_penman_monteith(stationId, altitude, latitude, allDates, weatherDir)

    nDays = numel(allDates);
    temp = readmatrix(fullfile(weatherDir, ['T', stationId, '.txt']), 'Delimiter', ',');
    Tmax = temp(max(1, end-nDays+1):end, 1);
    Tmin = temp(max(1, end-nDays+1):end, 2);

    Rh = importdata(fullfile(weatherDir, ['R', stationId, '.txt']));
    Rh = Rh(max(1, numel(Rh)-nDays+1):end);

    u = importdata(fullfile(weatherDir, ['W', stationId, '.txt']));
    u = u(max(1, numel(u)-nDays+1):end);

    Prcp = importdata(fullfile(weatherDir, ['P', stationId, '.txt']));
    Prcp = Prcp(max(1, numel(Prcp)-nDays+1):end);

    J = importdata(fullfile(weatherDir, 'dayOfYear.txt'));
    J = J(max(1, numel(J)-nDays+1):end);

    ET0 = zeros(nDays, 1);
    for T = 1:nDays
        Tm = (Tmax(T) + Tmin(T)) / 2;
        delt = 4098 * 0.6108 * exp(17.27 * Tm / (Tm + 237.3)) / (Tm + 237.3)^2;
        Pre = 101.3 * ((293 - 0.0065 * altitude) / 293)^5.26;
        Lam = 1.013e-3 * Pre / (0.622 * 2.45);
        emax = 0.6108 * exp(17.27 * Tmax(T) / (Tmax(T) + 237.3));
        emin = 0.6108 * exp(17.27 * Tmin(T) / (Tmin(T) + 237.3));
        es = (emax + emin) / 2;
        ea = Rh(T) * es;
        dr = 1 + 0.033 * cos(2 * pi * J(T));
        d = 0.409 * sin(2 * pi * J(T) - 1.39);
        fai = latitude * pi / 180;
        ws = acos(-tan(fai) * tan(d));
        Ra = 24 * 60 * 0.082 / pi * dr * (ws * sin(fai) * sin(d) + cos(fai) * cos(d) * sin(ws));
        N = 24 * ws / pi;
        P6 = Rh(T) / N;
        Rs = (0.25 + 0.5 * P6) * Ra;
        Rso = (0.75 + 2e-5 * altitude) * Ra;
        P7 = Rs / Rso;
        Rns = 0.77 * Rs;
        Tmaxk = Tmax(T) + 273.16;
        Tmink = Tmin(T) + 273.16;
        Rnl = 4.903e-9 / 2 * (Tmaxk^4 + Tmink^4) * (0.34 - 0.14 * sqrt(ea)) * (1.35 * P7 - 0.35);
        Rn = Rns - Rnl;
        G = 0;
        P1 = 1 + 0.34 * u(T);
        P2 = delt / (delt + Lam * P1);
        P3 = Lam / (delt + Lam * P1);
        P4 = 900 * u(T) / (Tm + 273);
        P5 = es - ea;
        ET0(T) = 0.408 * (Rn - G) * P2 + P3 * P4 * P5;
    end

end
