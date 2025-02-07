function [data_t, data_RA, data_Dec] = get_path_data(ephemeris_data, varargin)
% INPUTS:
%   ephemeris_data:     table, ephemeris data
% OPTIONALS:
%   'TimeRange':        1*2 datetime array, time range of the data. Default is []. If empty, use the whole data.
%   'SampleT':          datetime array, sample time. Default is []. If empty, use the original time. It should be
%                       evenly spaced.

% Parse optional arguments
p = inputParser;
addParameter(p, 'TimeRange', [], @(x)validateattributes(x, {'datetime'}, {'size', [1, 2]}));
addParameter(p, 'SampleT', [], @(x)validateattributes(x, {'datetime'}, {}));
parse(p, varargin{:});

% Extract the data
if ~isempty(p.Results.TimeRange)
    idx = ephemeris_data.("Date and Time") >= p.Results.TimeRange(1) & ephemeris_data.("Date and Time") <= p.Results.TimeRange(2);
    ephemeris_data = ephemeris_data(idx, :);
end
data_t = ephemeris_data.("Date and Time");
data_RA = convert_hms_str_to_degree(ephemeris_data.("RA (J2000)"));
data_Dec = convert_dms_str_to_degree(ephemeris_data.("Dec (J2000)"));
data_RA = rad2deg(unwrap(deg2rad(data_RA)));

% Sample the data
if ~isempty(p.Results.SampleT)
    data_RA = interp1(data_t, data_RA, p.Results.SampleT, 'spline');
    data_Dec = interp1(data_t, data_Dec, p.Results.SampleT, 'spline');
    data_t = p.Results.SampleT;
end
end