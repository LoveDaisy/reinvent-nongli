function degree_data = convert_hms_str_to_degree(hms_str_cell)
data_num = length(hms_str_cell);
degree_data = zeros(data_num, 3);
for i = 1:data_num
    degree_data(i,:) = sscanf(hms_str_cell{i}, '%dh%dm%fs');
end
degree_data = degree_data * [15; 15/60; 15/3600];

end