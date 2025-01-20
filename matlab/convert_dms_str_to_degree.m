function degree_data = convert_dms_str_to_degree(dms_str_cell)
data_num = length(dms_str_cell);
degree_data = zeros(data_num, 3);
for i = 1:data_num
    degree_data(i,:) = sscanf(dms_str_cell{i}, '%d°%d''%f"');
    if dms_str_cell{i}(1) == '-'
        % Negative
        for j = 1:3
            if abs(degree_data(i, j)) > 1e-3
                % The first non-zero digit should be negative
                degree_data(i, j) = -abs(degree_data(i, j));
                break;
            end
        end
    end
end
degree_data = dms2degrees(degree_data);

end