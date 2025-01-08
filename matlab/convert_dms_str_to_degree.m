function degree_data = convert_dms_str_to_degree(dms_str_cell)
cvt_fun = @(x)cell2mat(cellfun(@str2num, strsplit(x, {'°', '''', '"'}), 'UniformOutput', false));
degree_data = cell2mat(cellfun(cvt_fun, dms_str_cell, 'UniformOutput', false));
degree_data = dms2degrees(degree_data);
end