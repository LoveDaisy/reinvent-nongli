function [h_line, select_dt, select_alt] = plot_sun_transit(ax, dt_range)
% Read data and preprocess
fprintf('Reading data...');
sun_rts_data = read_data('RTS');
fprintf('done.\n');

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

% Set axis properties
configure_datetime_axis(ax);
xlabel(ax, 'Date and Time', 'FontSize', Config.AX_LBL_FONTSIZE);
ylabel(ax, 'Sun Altitude (degree)', 'FontSize', Config.AX_LBL_FONTSIZE);

% Reset the axis properties
ax.NextPlot = ax_next;
end