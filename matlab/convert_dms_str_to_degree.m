function degree_data = convert_dms_str_to_degree(dms_str_cell)
data_num = length(dms_str_cell);
degree_data = zeros(data_num, 3);
for i = 1:data_num
    degree_data(i,:) = sscanf(dms_str_cell{i}, '%d°%d''%f"');
end
degree_data = dms2degrees(degree_data);

end