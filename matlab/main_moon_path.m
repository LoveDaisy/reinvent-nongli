clear; close all; clc;

config.export_image = false;

% Read data and preprocess
moon_eph_data = read_data('ephemeris-moon');

t_start = datetime('2020-01-01 00:00:00');
t_end = datetime('2025-01-01 00:00:00');
moon_data = moon_eph_data(moon_eph_data.("Date and Time") >= t_start & moon_eph_data.("Date and Time") <= t_end,:);

% Reference full data
data_t = moon_data.("Date and Time");
fprintf('Converting moon RA and Dec...')
data_RA = convert_hms_str_to_degree(moon_data.("RA (J2000)"));
data_Dec = convert_dms_str_to_degree(moon_data.("Dec (J2000)"));
fprintf('done.\n');
data_RA = rad2deg(unwrap(deg2rad(data_RA)));

data_RA_smooth = fft_smooth(data_t, data_RA, 'PeriodRange', hours([5, 30]));
data_Dec_smooth = fft_smooth(data_t, data_Dec, 'PeriodRange', hours([5, 30]));

%%
% Single path
plot_idx = data_t >= datetime('2023-07-01 21:00:00') & data_t < datetime('2023-07-30');
[tmp_t, tmp_RA, tmp_Dec] = downsample_data(data_t(plot_idx), days(5), data_RA_smooth(plot_idx), data_Dec_smooth(plot_idx));

fig = figure(1); clf;
fig.Position(1) = 50;
fig.Position(3:4) = [16,9]*70;
ax = axes(fig, 'Position', [0.06, 0.09, 0.88, 0.86]);
h_moon = plot_with_star_map(ax, data_RA_smooth(plot_idx), data_Dec_smooth(plot_idx), ...
    tmp_RA, tmp_Dec, ...
    'RARangeShift', -180, 'Join', [true, false]);
h_moon{1}.LineWidth = 2;
h_moon{1}.Color = Config.COLOR_PALETTE(5,:);
h_moon{2}.MarkerSize = 10;
h_moon{2}.Color = Config.COLOR_PALETTE(3,:);
h_moon{2}.MarkerFaceColor = Config.COLOR_PALETTE(3,:);

annotate_points(ax, mod(tmp_RA+180, 360)-180, tmp_Dec, string(tmp_t, 'yyyy-MM-dd HH:mm'), ...
    'OffsetX', [3, 3, -3, -3, -2, -3], 'OffsetY', [-20, -15, 15, 15, 15, -15]);

if config.export_image
    saveas(fig, '../img/moon_path.png');
end

clear tmp_* plot_idx;

%%
% Multiple paths
plot_idx1 = data_t >= datetime('2020-07-01 21:00:00') & data_t < datetime('2020-07-30');
plot_idx2 = data_t >= datetime('2024-07-01 21:00:00') & data_t < datetime('2024-07-30');

fig = figure(2); clf;
fig.Position(1) = 150;
fig.Position(3:4) = [16,9]*70;
ax = axes(fig, 'Position', [0.06, 0.09, 0.88, 0.86]);
h_moon = plot_with_star_map(ax, data_RA_smooth(plot_idx1), data_Dec_smooth(plot_idx1), ...
    data_RA_smooth(plot_idx2), data_Dec_smooth(plot_idx2), ...
    'RARangeShift', -180, 'Join', [true, true]);
h_moon{1}.LineWidth = 2;
h_moon{1}.Color = Config.COLOR_PALETTE(5,:);
h_moon{2}.LineWidth = 2;
h_moon{2}.Color = Config.COLOR_PALETTE(5,:);

if config.export_image
    saveas(fig, '../img/moon_ascending_moving.png');
end
