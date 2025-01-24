clear; close all; clc;

config.export_image = false;

% Read data and preprocess
moon_eph_data = read_data('ephemeris-moon');
sun_eph_data = read_data('ephemeris-sun');

t_start = datetime('2020-01-01 00:00:00');
t_end = datetime('2025-01-02 00:00:00');
moon_data = moon_eph_data(moon_eph_data.("Date and Time") >= t_start & moon_eph_data.("Date and Time") <= t_end,:);
sun_data = sun_eph_data(sun_eph_data.("Date and Time") >= t_start & sun_eph_data.("Date and Time") <= t_end,:);

fprintf('Converting sun altitude...')
sun_alt = convert_dms_str_to_degree(sun_data.Altitude);
fprintf('done.\n');
fprintf('Converting moon altitude and phase...')
moon_alt = convert_dms_str_to_degree(moon_data.Altitude);
moon_phase = convert_pct_str_to_num(moon_data.Phase);
fprintf('done.\n');
data_sel = (interp1(sun_data.("Date and Time"), sun_alt, moon_data.("Date and Time")) < -2 & moon_phase >= 0.02 & ...
    moon_phase < 0.25 & moon_alt > 1) | (moon_phase >= 0.25 & moon_alt > 0);

clear sun_data sun_alt moon_alt moon_phase;

% Reference full data
data_t = moon_data.("Date and Time");
fprintf('Converting moon RA and Dec...')
data_RA = convert_hms_str_to_degree(moon_data.("RA (J2000)"));
data_Dec = convert_dms_str_to_degree(moon_data.("Dec (J2000)"));
fprintf('done.\n');
data_RA = rad2deg(unwrap(deg2rad(data_RA)));

%%
% fig = figure(1); clf;
% fig.Position(1) = 50;
% fig.Position(3:4) = Config.FIG_SIZE;
% ax = axes(fig, 'Position', [0.07, 0.1, 0.9, 0.85]);
% 
% h_eq = plot_sph(ax, 0:359.99, 0);
% h_eq.LineStyle = '--';
% h_eq.Color = 'k';
% h_moon = plot_sph(ax, data_RA, data_Dec);
% 
% ax.Projection = 'perspective';
% [cam_x, cam_y, cam_z] = sph2cart(deg2rad(-30), deg2rad(10), 10);
% ax.CameraPosition = [cam_x, cam_y, cam_z];
% ax.DataAspectRatio = [1,1,1];
% grid(ax, 'on');

%% Apparent Speed
% Compute velocity
[v_RA, v_Dec] = compute_sph_velocity(data_t, data_RA, data_Dec);
v_sph = sqrt(v_RA.^2 + v_Dec.^2);
v_sph_smooth = fft_smooth(data_t, v_sph, 'PowerTh', 0.002, 'PeriodRanges', hours([5, 30]));

% Observable data
v_sph_smooth_obs = v_sph_smooth;
v_sph_smooth_obs(~data_sel) = nan;

% Downsample
[data_t_obs, v_sph_smooth_obs] = downsample_data(data_t, hours(3), v_sph_smooth_obs);

fig = figure(2); clf;
fig.Position(1) = 250;
fig.Position(3:4) = Config.get_figure_size(2);
ax1 = axes(fig, 'Position', [0.07, 0.56, 0.9, 0.40]);
ax2 = axes(fig, 'Position', [0.07, 0.08, 0.9, 0.40]);

t_range_start = datetime('2023-03-14');
t_range_end = datetime('2024-03-15');
zoom_idx = data_t_obs >= t_range_start & data_t_obs < t_range_end;

h_line1 = plot(ax1, data_t_obs(zoom_idx), v_sph_smooth_obs(zoom_idx), '.');
h_line1.Color = Config.COLOR_PALETTE(1,:);
h_line1.MarkerSize = 9;
set(ax1, Config.AX_BASE_STYLE{:});
ylabel(ax1, 'Apparent Speed (deg/day)', 'FontSize', Config.AX_LBL_FONTSIZE);
configure_datetime_axis(ax1);

t_range_start = datetime('2021-09-01');
t_range_end = datetime('2024-09-01');
zoom_idx = data_t >= t_range_start & data_t < t_range_end;
zoom_idx_obs = data_t_obs >= t_range_start & data_t_obs < t_range_end;

h_line2 = plot(ax2, data_t(zoom_idx), v_sph_smooth(zoom_idx), '-', ...
    data_t_obs(zoom_idx_obs), v_sph_smooth_obs(zoom_idx_obs), '.');
h_line2(1).Color = [0,0,0,.4];
h_line2(2).Color = Config.COLOR_PALETTE(1,:);
h_line2(2).MarkerSize = 4;
set(ax2, Config.AX_BASE_STYLE{:});
ylabel(ax2, 'Apparent Speed (deg/day)', 'FontSize', Config.AX_LBL_FONTSIZE);
ax2.XLim = [t_start + days(30), t_end - days(30)];
configure_datetime_axis(ax2);

annotate_zoom_range([ax1, ax2]);

if config.export_image
    saveas(fig, '../img/moon_speed_curve.png');
end

%% Spectrum Analysis (FFT + MUSIC)
fig = figure(3); clf;
fig.Position(1:2) = [50, 50];
fig.Position(3:4) = Config.FIG_SIZE;
ax = axes(fig, 'Position', [0.07, 0.1, 0.9, 0.85]);
ax_inset = axes(fig, 'Position', [0.14, 0.45, 0.31, 0.45]);

period_lim = [12, 36];
ref_period = 27.554550;

% FFT
[data_t_ds, v_sph_smooth_ds] = downsample_data(data_t, hours(3), v_sph_smooth);   % Downsample
data_t_days = days(data_t - dateshift(t_start, 'start', 'day'));
data_t_ds_days = days(data_t_ds - dateshift(t_start, 'start', 'day'));
[T_fft, y_fft, h_fft] = plot_spectrum(ax, data_t_days, v_sph_smooth, ...
    'SpectrumArgs', {'PeriodLim', period_lim});
h_fft{1}.Marker = 'o';
h_fft{1}.MarkerSize = 5;

[T_fft_zp, y_fft_zp, h_fft_zp] = plot_spectrum(ax, data_t_days, v_sph_smooth,...
    'FitPeak', true, 'SpectrumFunc', @compute_fft_spectrum, 'SpectrumArgs', ...
    {'PeriodLim', period_lim, 'Window', 'none', 'ZeroPaddingFactor', 50, 'ZeroPaddingToPower2', true});
h_fft_zp{1}.Color = Config.COLOR_PALETTE(2, :);

% MUSIC
[T_music, y_music, h_music, h_ref] = plot_spectrum([ax, ax_inset], data_t_ds_days, v_sph_smooth_ds, ...
    'Reference', ref_period, 'FitPeak', true, 'SpectrumFunc', @compute_music_spectrum, 'SpectrumArgs', ...
    {[period_lim(1):.02:period_lim(2), 27.4:.0001:27.7, 31.5:.0002:32.1, 14.7:.0002:14.8], ...
    'NoiseSubspace', -25, 'ScaleFactor', 2.8});
h_music{1}.Color = Config.COLOR_PALETTE(3,:);
h_music{1}.LineWidth = 3.0;
h_music{2}.Color = Config.COLOR_PALETTE(3,:);

legend(ax, [h_fft{1}, h_fft_zp{1}, h_music{1}, h_ref{1}], ...
    {'FFT (basic)', 'FFT (zero-padding)', 'MUSIC', 'True Value'}, ...
    'Location', 'northeast', 'FontSize', Config.AX_LGD_FONTSIZE);
set(ax, Config.AX_BASE_STYLE{:});
ax.XLim = period_lim;
xlabel(ax, 'Period (days)', 'FontSize', Config.AX_LBL_FONTSIZE);

annotate_points(ax, [T_fft, T_fft_zp, T_music], [y_fft, y_fft_zp, y_music], ...
    arrayfun(@(x, y)sprintf(['%.' y 'f days'], x), [T_fft, T_fft_zp, T_music], ['2', '3', '5'], 'UniformOutput', false), ...
    'OffsetX', [1.3, -1.3, -1.3], 'OffsetY', 0.3e4);

set(ax_inset, Config.AX_BASE_STYLE{:});
ax_inset.YTick = [];
ax_inset.XLim = [27.45, 27.65];

if config.export_image
    saveas(fig, '../img/anomalistic_spectrum.png');
end

%% Predict
% Only using synodic period 29.530589 days
dt0 = datetime('2019-12-26 14:08:15') + seconds(0.2);
new_moons = dt0 + days(29.530589) * (1:1000)';
