function hruId = format_hru_id(rawId, cfg)
%FORMAT_HRU_ID  Format an HRU identifier as a SWAT/AquaCrop folder name

    if isnumeric(rawId)
        numericId = rawId;
    else
        numericId = str2double(char(string(rawId)));
    end

    if cfg.hru.idPadding > 0
        hruId = sprintf(['%0', num2str(cfg.hru.idPadding), 'd'], round(numericId));
    else
        hruId = char(string(round(numericId)));
    end

end
