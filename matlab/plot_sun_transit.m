function [h_line, select_dt, select_alt] = plot_sun_transit(ax, sun_rts_data, dt_range, varargin)
% INPUTS
%   ax:                 axis object
%   sun_rts_data:       RTS data table
%   dt_range:           datetime range
% OPTIONALS
%   'ShowValleys':          {false} | true, show valleys
%   'ShowValleyIntervals':  {false} | true, show valley intervals
%   'OffsetArrow':          {25}, offset arrow, in percentage of y-axis limit
%   'OffsetText':           {31}, offset text, in percentage of y-axis limit

% Parse optional arguments
p = inputParser;
addParameter(p, 'ShowValleys', false, @islogical);
addParameter(p, 'ShowValleyIntervals', false, @islogical);
addParameter(p, 'OffsetArrow', 13, @isnumeric);
addParameter(p, 'OffsetText', 15.5, @isnumeric);
parse(p, varargin{:});

data_mask = sun_rts_data.Transit >= dt_range(1) & sun_rts_data.Transit < dt_range(2);
select_dt = sun_rts_data.Transit(data_mask);
select_alt = sun_rts_data.Altitude(data_mask);
select_alt = convert_dms_str_to_degree(select_alt);

ax_next = ax.NextPlot;
ax.NextPlot = 'add';

% Plot the moon phase curve
h_line = plot(ax, select_dt, select_alt, Config.REGULAR_LINE_STYLE{:});
if length(select_alt) < 200
    h_line.Marker = 'o';
end

if p.Results.ShowValleys
    [valley_val, valley_idx] = findpeaks(-select_alt);
    valley_val = -valley_val;
    valley_dt = select_dt(valley_idx);
    plot(ax, valley_dt, valley_val, 'o', 'MarkerSize', 8, 'MarkerFaceColor', Config.COLOR_PALETTE(2, :), ...
        'MarkerEdgeColor', 'none', 'LineWidth', 1.2);
end

% Set axis properties
configure_datetime_axis(ax);
xlabel(ax, 'Date and Time', 'FontSize', Config.AX_LBL_FONTSIZE);
ylabel(ax, 'Sun Altitude (degree)', 'FontSize', Config.AX_LBL_FONTSIZE);

if p.Results.ShowValleys && p.Results.ShowValleyIntervals
    y_range = diff(ax.YLim);
    ant_options = {'OffsetArrow', p.Results.OffsetArrow / 100 * y_range, 'OffsetText', p.Results.OffsetText / 100 * y_range, ...
        'textformatfunc', @(x,y)sprintf('%d days', round(days(diff(x))))};
    annotate_line_segment(ax, valley_dt, valley_val, ant_options{:});
end

% Reset the axis properties
ax.NextPlot = ax_next;
end