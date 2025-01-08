function data = read_data(data_name)
data_folder = '../data';
filename = sprintf('%s/%s.csv', data_folder, data_name);

if ~isfile(filename)
    % If the file does not exist, convert excel to csv
    fprintf('Converting xlsx to csv...');
    convert_xlsx_to_csv(sprintf('%s/%s.xlsx', data_folder, data_name));
    fprintf('done\n');
end
% Read the data from the csv file.
fprintf('Reading data...');
data = readtable(filename, 'VariableNamingRule', 'preserve');
fprintf('done\n');
end