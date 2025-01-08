function [h_line, select_dt, select_alt] = plot_sun_altitude(ax, sun_data, dt_range)
% INPUTS
%   ax:             axis object
%   sun_data:       sun data table, which is exported from stellarium
%   dt_range:       datetime range

data_mask = sun_data.("Date and Time") >= dt_range(1) & sun_data.("Date and Time") < dt_range(2);
select_dt = sun_data.("Date and Time")(data_mask);
select_alt = sun_data.Altitude(data_mask);
select_alt = convert_dms_str_to_degree(select_alt);

data_mask = select_alt > 0;
select_alt(~data_mask) = nan;


ax_next = ax.NextPlot;
ax.NextPlot = 'add';

% Plot the sun altitude curve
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