function hruTable = load_hru_index(cfg)
%LOAD_HRU_INDEX  Read the HRU index table and drop invalid rows

    hruTable = readtable(cfg.hru.indexFile);
    idCol = cfg.hru.idColumn;

    if ~ismember(idCol, hruTable.Properties.VariableNames)
        error('hruindex missing column: %s', idCol);
    end

    validRows = ~ismissing(hruTable.(idCol));
    hruTable = hruTable(validRows, :);

end
