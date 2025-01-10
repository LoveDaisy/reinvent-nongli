function degree_data = convert_hms_str_to_degree(hms_str_cell)
cvt_fun = @(x)cell2mat(cellfun(@str2num, strsplit(x, {'h', 'm', 's'}), 'UniformOutput', false));
degree_data = cell2mat(cellfun(cvt_fun, hms_str_cell, 'UniformOutput', false));
degree_data = degree_data * [15; 15/60; 15/3600];
end