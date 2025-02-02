clear; close all; clc;

config.export_image = false;

% Read data and preprocess
sun_eph_data = read_data('ephemeris-sun');

t_start = datetime('2020-01-01 00:00:00');
t_end = datetime('2025-01-02 00:00:00');
sun_data = sun_eph_data(sun_eph_data.("Date and Time") >= t_start & sun_eph_data.("Date and Time") <= t_end,:);

fprintf('Converting sun altitude...')
sun_alt = convert_dms_str_to_degree(sun_data.Altitude);
fprintf('done.\n');
data_sel = sun_alt > 0;
clear sun_alt;

% Reference full data
data_t = sun_data.("Date and Time");
fprintf('Converting moon RA and Dec...')
data_RA = convert_hms_str_to_degree(sun_data.("RA (J2000)"));
data_Dec = convert_dms_str_to_degree(sun_data.("Dec (J2000)"));
fprintf('done.\n');
data_RA = rad2deg(unwrap(deg2rad(data_RA)));

%% Apparent Speed
% Compute velocity
[v_RA, v_Dec] = compute_sph_velocity(data_t, data_RA, data_Dec);
v_sph = sqrt(v_RA.^2 + v_Dec.^2);
v_sph_smooth = fft_smooth(data_t, v_sph, 'PowerTh', 0.002, 'PeriodRanges', hours([0.1, 4; 22, 28]));

% Observable data
v_sph_smooth_obs = v_sph_smooth;
v_sph_smooth_obs(~data_sel) = nan;

% Downsample
[data_t_obs, v_sph_smooth_obs] = downsample_data(data_t, hours(12), v_sph_smooth_obs);

fig = figure(1); clf;
fig.Position(1) = 250;
fig.Position(3:4) = Config.get_figure_size(3);
ax1 = axes(fig, 'Position', [0.07, 0.70, 0.9, 0.27]);
ax2 = axes(fig, 'Position', [0.07, 0.375, 0.9, 0.27]);
ax3 = axes(fig, 'Position', [0.07, 0.06, 0.9, 0.27]);

t_range_start = datetime('2023-04-01');
t_range_end = datetime('2023-07-01');
zoom_idx = data_t_obs >= t_range_start & data_t_obs < t_range_end;

h_line1 = plot(ax1, data_t_obs(zoom_idx), v_sph_smooth_obs(zoom_idx), '.');
h_line1.Color = Config.COLOR_PALETTE(1,:);
h_line1.MarkerSize = 9;
set(ax1, Config.AX_BASE_STYLE{:});
ylabel(ax1, 'Apparent Speed (deg/day)', 'FontSize', Config.AX_LBL_FONTSIZE);
configure_datetime_axis(ax1);

t_range_start = datetime('2023-01-01');
t_range_end = datetime('2024-01-01');
zoom_idx = data_t_obs >= t_range_start & data_t_obs < t_range_end;

h_line2 = plot(ax2, data_t_obs(zoom_idx), v_sph_smooth_obs(zoom_idx), '.');
h_line2.Color = Config.COLOR_PALETTE(1,:);
h_line2.MarkerSize = 7;
set(ax2, Config.AX_BASE_STYLE{:});
ylabel(ax2, 'Apparent Speed (deg/day)', 'FontSize', Config.AX_LBL_FONTSIZE);
configure_datetime_axis(ax2);

t_range_start = datetime('2020-11-01');
t_range_end = datetime('2024-09-01');
zoom_idx = data_t >= t_range_start & data_t < t_range_end;
zoom_idx_obs = data_t_obs >= t_range_start & data_t_obs < t_range_end;

h_line3 = plot(ax3, data_t(zoom_idx), v_sph_smooth(zoom_idx), '-', ...
    data_t_obs(zoom_idx_obs), v_sph_smooth_obs(zoom_idx_obs), '.');
h_line3(1).Color = [0,0,0,.4];
h_line3(2).Color = Config.COLOR_PALETTE(1,:);
h_line3(2).MarkerSize = 4;
set(ax3, Config.AX_BASE_STYLE{:});
ylabel(ax3, 'Apparent Speed (deg/day)', 'FontSize', Config.AX_LBL_FONTSIZE);
ax3.XLim = [t_start + days(30), t_end - days(30)];
configure_datetime_axis(ax3);

annotate_zoom_range([ax1, ax2]);
annotate_zoom_range([ax2, ax3]);

if config.export_image
    saveas(fig, '../img/sun_speed_curve.png');
end



