function val = convert_pct_str_to_num(pct_str_cell)
data_num = length(pct_str_cell);
val = zeros(data_num, 1);
for i = 1:data_num
    val(i) = sscanf(pct_str_cell{i}, '%f%%');
end
val = val / 100;
end