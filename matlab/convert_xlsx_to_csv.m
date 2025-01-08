function data = convert_xlsx_to_csv(filename)
% Split the filename into the name and extension
[filepath, name, ext] = fileparts(filename);
% Check if the file is an xlsx file
if ~strcmp(ext, '.xlsx')
    error('The file is not an xlsx file');
end
csv_filename = sprintf('%s/%s.csv', filepath, name);

% Read the xlsx file
fprintf('Converting %s to %s\n', filename, csv_filename);
data = readtable(filename, 'VariableNamingRule', 'preserve');

% Write the data to a csv file
writetable(data, csv_filename);
end