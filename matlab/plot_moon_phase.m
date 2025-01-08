function [h_line, select_dt, select_phase] = plot_moon_phase(ax, dt_range, varargin)
% INPUTS
%   ax:             axis object
%   dt_range:       datetime range
% OPTIONALS:
%   threshold:      minimum phase value to plot, default 0.05 (5%)

% Parse optional arguments
p = inputParser;
addParameter(p, 'threshold', 0.05, @isnumeric);
parse(p, varargin{:});

% Read data and preprocess
fprintf('Reading data...');
moon_data = read_data('ephemeris-moon-Az_Alt');
fprintf('done.\n');

data_mask = moon_data.("Date and Time") >= dt_range(1) & moon_data.("Date and Time") < dt_range(2);
select_dt = moon_data.("Date and Time")(data_mask);
select_phase = moon_data.Phase(data_mask);
select_phase = convert_pct_str_to_num(select_phase);

data_mask = select_phase > p.Results.threshold;
select_phase(~data_mask) = nan;
select_phase = select_phase * 100;

ax_next = ax.NextPlot;
ax.NextPlot = 'add';

% Plot the moon phase curve
h_line = plot(ax, select_dt, select_phase, Config.REGULAR_LINE_STYLE{:});
if length(select_phase) < 200
    h_line.Marker = 'o';
end

% Set axis properties
configure_datetime_axis(ax);
xlabel(ax, 'Date and Time', 'FontSize', Config.AX_LBL_FONTSIZE);
ylabel(ax, 'Moon Phase (%)', 'FontSize', Config.AX_LBL_FONTSIZE);

% Reset the axis properties
ax.NextPlot = ax_next;
end