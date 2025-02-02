clear; close all; clc;

config.export_image = false;

% Read data and preprocess
sun_eph_data = read_data('ephemeris-sun');

t_start = datetime('2020-01-01 00:00:00');
t_end = datetime('2025-01-01 00:00:00');
sun_data = sun_eph_data(sun_eph_data.("Date and Time") >= t_start & sun_eph_data.("Date and Time") <= t_end,:);

% Reference full data
data_t = sun_data.("Date and Time");
fprintf('Converting sun RA and Dec...')
data_RA = convert_hms_str_to_degree(sun_data.("RA (J2000)"));
data_Dec = convert_dms_str_to_degree(sun_data.("Dec (J2000)"));
fprintf('done.\n');
data_RA = rad2deg(unwrap(deg2rad(data_RA)));

%%
% Single path
plot_idx = data_t >= datetime('2022-07-01 12:00:00') & data_t < datetime('2023-07-02');
[tmp_t, tmp_RA, tmp_Dec] = downsample_data(data_t(plot_idx), days(60), data_RA(plot_idx), data_Dec(plot_idx));

fig = figure(1); clf;
fig.Position(1) = 50;
fig.Position(3:4) = [16,9]*70;
ax = axes(fig, 'Position', [0.06, 0.09, 0.88, 0.86]);
h_sun = plot_with_star_map(ax, data_RA(plot_idx), data_Dec(plot_idx), ...
    tmp_RA, tmp_Dec, ...
    'RARangeShift', -180, 'Join', [true, false]);
h_sun{1}.LineWidth = 2;
h_sun{1}.Color = Config.COLOR_PALETTE(3,:);
h_sun{2}.MarkerSize = 10;
h_sun{2}.Color = Config.COLOR_PALETTE(2,:);
h_sun{2}.MarkerFaceColor = Config.COLOR_PALETTE(2,:);

annotate_points(ax, mod(tmp_RA+180, 360)-180, tmp_Dec, string(tmp_t, 'yyyy-MM-dd'), ...
    'OffsetX', [3, 3, -3, -3, -2, -3, -3], 'OffsetY', [-20, -15, 15, 15, 15, -15, 15]);

if config.export_image
    saveas(fig, '../img/sun_path.png');
end

clear tmp_* plot_idx;

