function [h_line, select_dt, select_phase] = plot_moon_phase(ax, moon_data, dt_range, varargin)
% INPUTS
%   ax:             axis object
%   moon_data:      moon data table, which is exported from stellarium
%   dt_range:       datetime range
% OPTIONALS:
%   'threshold':            minimum phase value to plot, default 0.05 (5%)
%   'ShowPeaks':            {false} | true, show peaks
%   'ShowPeakIntervals':    {false} | true, show peak intervals
%   'PeakDir':              {'max'} | 'min' | 'both', peak direction
%   'OffsetArrow':          {0}, offset arrow, in percentage of y-axis limit
%   'OffsetText':           {0}, offset text, in percentage of y-axis limit

% Parse optional arguments
p = inputParser;
addParameter(p, 'threshold', 0.05, @isnumeric);
addParameter(p, 'ShowPeaks', false, @islogical);
addParameter(p, 'ShowPeakIntervals', false, @islogical);
addParameter(p, 'PeakDir', 'max', @(x)any(validatestring(x, {'max', 'min', 'both'})));
addParameter(p, 'OffsetArrow', 0, @isnumeric);
addParameter(p, 'OffsetText', 0, @isnumeric);
parse(p, varargin{:});

data_mask = moon_data.("Date and Time") >= dt_range(1) & moon_data.("Date and Time") < dt_range(2);
select_dt = moon_data.("Date and Time")(data_mask);
select_phase = moon_data.Phase(data_mask);
select_phase = convert_pct_str_to_num(select_phase);
select_phase = select_phase * 100;

data_mask = (select_phase / 100) > p.Results.threshold;
select_phase_nan = select_phase;
select_phase_nan(~data_mask) = nan;

ax_next = ax.NextPlot;
ax.NextPlot = 'add';

% Plot the moon phase curve
h_line = plot(ax, select_dt, select_phase_nan, Config.REGULAR_LINE_STYLE{:});
if length(select_phase) < 200
    h_line.Marker = 'o';
end

if p.Results.ShowPeaks
    if strcmp(p.Results.PeakDir, 'max') || strcmp(p.Results.PeakDir, 'both')
        [peak_val_pos, peak_idx] = findpeaks(select_phase);
        peak_dt_pos = select_dt(peak_idx);
        plot(ax, peak_dt_pos, peak_val_pos, 'o', 'MarkerSize', 8, 'MarkerFaceColor', Config.COLOR_PALETTE(2, :), ...
            'MarkerEdgeColor', 'none', 'LineWidth', 1.2);
    end
    if strcmp(p.Results.PeakDir, 'min') || strcmp(p.Results.PeakDir, 'both')
        [peak_val_neg, peak_idx] = findpeaks(-select_phase);
        peak_val_neg = -peak_val_neg;
        peak_dt_neg = select_dt(peak_idx);
        plot(ax, peak_dt_neg, peak_val_neg, 'o', 'MarkerSize', 8, 'MarkerFaceColor', Config.COLOR_PALETTE(2, :), ...
            'MarkerEdgeColor', 'none', 'LineWidth', 1.2);
    end
end

% Set axis properties
configure_datetime_axis(ax);
xlabel(ax, 'Date and Time', 'FontSize', Config.AX_LBL_FONTSIZE);
ylabel(ax, 'Moon Phase (%)', 'FontSize', Config.AX_LBL_FONTSIZE);

if p.Results.ShowPeaks && p.Results.ShowPeakIntervals
    y_range = diff(ax.YLim);
    if p.Results.PeakDir == "max" || p.Results.PeakDir == "both"
        ant_options = {'OffsetArrow', -abs(p.Results.OffsetArrow) / 100 * y_range, 'OffsetText', -abs(p.Results.OffsetText) / 100 * y_range, ...
            'textformatfunc', @(x,y)sprintf('%d days', round(days(diff(x))))};
        annotate_line_segment(ax, peak_dt_pos, peak_val_pos, ant_options{:});
    end
    if p.Results.PeakDir == "min" || p.Results.PeakDir == "both"
        ant_options = {'OffsetArrow', abs(p.Results.OffsetArrow) / 100 * y_range, 'OffsetText', abs(p.Results.OffsetText) / 100 * y_range, ...
            'textformatfunc', @(x,y)sprintf('%d days', round(days(diff(x))))};
        annotate_line_segment(ax, peak_dt_neg, peak_val_neg, ant_options{:});
    end
end

% Reset the axis properties
ax.NextPlot = ax_next;
end