function val = convert_pct_str_to_num(pct_str_cell)
val = cellfun(@(x) str2double(x(1:end-1))/100, pct_str_cell);
end