function data = read_data(data_name)
data_folder = '../data';
filename = sprintf('%s/%s.csv', data_folder, data_name);

if ~isfile(filename)
    % If the file does not exist, convert excel to csv
    convert_xlsx_to_csv(sprintf('%s/%s.xlsx', data_folder, data_name));
end
% Read the data from the csv file.
data = readtable(filename, 'VariableNamingRule', 'preserve');
end