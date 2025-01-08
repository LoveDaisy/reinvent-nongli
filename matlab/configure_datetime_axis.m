function configure_datetime_axis(ax)
ax_xlim_diff = diff(ax.XLim);
% Then find the datetime range for all curves.
dt_range = [ax.XLim(2), ax.XLim(1)];
lines = ax.Children;
for i = 1:length(lines)
    if isa(lines(i), 'matlab.graphics.chart.primitive.Line')
        x_data = lines(i).XData;
        x_data = x_data(~isnan(lines(i).YData));
        dt_range(1) = min(dt_range(1), min(x_data));
        dt_range(2) = max(dt_range(2), max(x_data));
    end
end

% Adjust xlim
% Case 1: curve range is too small
if dt_range(1) - ax.XLim(1) > 0.05 * ax_xlim_diff
    ax.XLim(1) = dt_range(1);
end
if ax.XLim(2) - dt_range(2) > 0.05 * ax_xlim_diff
    ax.XLim(2) = dt_range(2);
end
ax_xlim_diff = diff(ax.XLim);
% Case 2: curve range is too large, too close to the edge
if abs(ax.XLim(1) - dt_range(1)) < 0.02 * ax_xlim_diff 
    ax.XLim(1) = dt_range(1) - 0.02 * ax_xlim_diff;
end
if abs(ax.XLim(2) - dt_range(2)) < 0.02 * ax_xlim_diff 
    ax.XLim(2) = dt_range(2) + 0.02 * ax_xlim_diff;
end
ax_xlim_diff = diff(ax.XLim);
ax_xtick = ax.XTick;
% Case 3: xticks are too close to the edge
if abs(ax.XLim(1) - ax_xtick(1)) < 0.008 * ax_xlim_diff 
    ax.XLim(1) = ax_xtick(1) - 0.008 * ax_xlim_diff;
end
if abs(ax.XLim(2) - ax_xtick(end)) < 0.008 * ax_xlim_diff 
    ax.XLim(2) = ax_xtick(end) + 0.008 * ax_xlim_diff;
end
ax_xlim_diff = diff(ax.XLim);
ax_xtick = ax.XTick;

% Set axis properties
set(ax, Config.AX_BASE_STYLE{:});
if ax_xlim_diff <= days(1)
    xtickformat(ax, 'HH:mm');
elseif ax_xlim_diff <= days(7)
    xtickformat(ax, 'HH');
elseif ax_xlim_diff <= years(1)
    xtickformat(ax, 'MM-dd');
else
    xtickformat(ax, 'yyyy-MM-dd');
end

% Adjust xticks
intv_seq = [hours(1), hours(2), hours(3), hours(6), hours(12), ...
    days(1), days(3), days(7), days(14), days(30), days(90), days(180), years(1)];
intv_major = (ax_xtick(end) -ax_xtick(1)) / 4;
intv_minor = (ax_xtick(end) -ax_xtick(1)) / 9;
intv_used = [];
for i = 1:length(intv_seq)
    if intv_minor <= intv_seq(i) && intv_seq(i) <= intv_major
        intv_used = intv_seq(i);
        break;
    end
end
if length(ax_xtick) < 5 && ~isempty(intv_used)
    if intv_used == days(14)
        t1 = dateshift(ax_xtick(1):days(30):ax_xtick(end), 'start', 'month', 'nearest');
        t2 = t1 + intv_used;
        new_ticks = unique([t1, t2]);
    else
        new_ticks = ax_xtick(1):intv_used:ax_xtick(end);
    end
    if intv_used >= days(30)
        new_ticks = dateshift(new_ticks, 'start', 'month', 'nearest');
    end
    ax.XTick = new_ticks;
end

% Add date range legend.
if ax_xlim_diff <= days(1)
    lgd_text = string(dt_range(1), 'yyyy-MM-dd');
else
    lgd_text = string(dt_range(1), 'yyyy-MM-dd') + ' to ' + string(dt_range(2), 'yyyy-MM-dd');
end
lgd_style = {'HorizontalAlignment', 'left', 'VerticalAlignment', 'top', 'FontSize', Config.AX_FONTSIZE, ...
    'BackgroundColor', [1, 1, 1, 0.8]};
text(ax, 0.03 * ax_xlim_diff + ax.XLim(1), 0.95 * diff(ax.YLim) + ax.YLim(1), lgd_text, lgd_style{:});
end