clear; close all; clc;

config.export_image = false;

% Read data and preprocess
moon_eph_data = read_data('ephemeris-moon');
sun_eph_data = read_data('ephemeris-sun');

t_start = datetime('2020-02-01 00:00:00');
t_end = datetime('2024-11-02 00:00:00');
moon_data = moon_eph_data(moon_eph_data.("Date and Time") >= t_start & moon_eph_data.("Date and Time") <= t_end,:);
sun_data = sun_eph_data(sun_eph_data.("Date and Time") >= t_start & sun_eph_data.("Date and Time") <= t_end,:);

fprintf('Converting sun altitude...')
sun_alt = convert_dms_str_to_degree(sun_data.Altitude);
fprintf('done.\n');
fprintf('Converting moon altitude and phase...')
moon_alt = convert_dms_str_to_degree(moon_data.Altitude);
moon_phase = convert_pct_str_to_num(moon_data.Phase);
fprintf('done.\n');
data_sel = (interp1(sun_data.("Date and Time"), sun_alt, moon_data.("Date and Time")) < -1 & moon_phase >= 0.05 & ...
    moon_phase < 0.25 & moon_alt > 1) | (moon_phase >= 0.25 & moon_alt > 0);

clear sun_data sun_alt moon_alt moon_phase;

% Reference full data
data_t = moon_data.("Date and Time");
dt = data_t(2) - data_t(1);
fprintf('Converting moon RA and Dec...')
data_RA = convert_hms_str_to_degree(moon_data.("RA (J2000)"));
data_Dec = convert_dms_str_to_degree(moon_data.("Dec (J2000)"));
fprintf('done.\n');
data_RA = rad2deg(unwrap(deg2rad(data_RA)));

%%
fig = figure(1); clf;
fig.Position(1) = 50;
fig.Position(3:4) = Config.FIG_SIZE;
ax = axes(fig, 'Position', [0.07, 0.1, 0.9, 0.85]);

h_eq = plot_sph(ax, 0:359.99, 0);
h_eq.LineStyle = '--';
h_eq.Color = 'k';
[h_moon, xyz] = plot_sph(ax, data_RA, data_Dec);

ax.Projection = 'perspective';
[cam_x, cam_y, cam_z] = sph2cart(deg2rad(-30), deg2rad(10), 10);
ax.CameraPosition = [cam_x, cam_y, cam_z];
ax.DataAspectRatio = [1,1,1];
grid(ax, 'on');

[coef, score, ~] = pca(xyz);
if det(coef) < 0
    score = [score(:,2), score(:,1), score(:,3)];
end
[lambda, phi, ~] = cart2sph(score(:,1), score(:,2), score(:,3));
lambda = rad2deg(unwrap(lambda));
phi = rad2deg(phi);

clear coef score latent x y z xyz_obs xyz;

%%
% Observable data
data_RA_obs = data_RA;
data_RA_obs(~data_sel) = nan;
data_Dec_obs = data_Dec;
data_Dec_obs(~data_sel) = nan;

lambda_obs = lambda;
lambda_obs(~data_sel) = nan;
phi_obs = phi;
phi_obs(~data_sel) = nan;

% Downsample
[data_t_obs, data_RA_obs, data_Dec_obs, lambda_obs] = downsample_data(data_t, hours(4), ...
    data_RA_obs, data_Dec_obs, lambda_obs);

% Compute diff
[x_val_obs, ~, yRA_diff_obs, yDec_diff_obs, yLambda_diff_obs] = compute_diff(data_t_obs, days(1), ...
    data_RA_obs, data_Dec_obs, lambda_obs);
[x_val, ~, yRA_diff, yLambda_diff] = compute_diff(data_t, days(1), data_RA, lambda);

% Smooth diff curve
tmp_fft = fft(yLambda_diff - mean(yLambda_diff));
tmp_fft = tmp_fft(1:ceil(length(tmp_fft)/2));
tmp_fft_period = (max(x_val) - min(x_val)) ./ ((1:length(tmp_fft))' - 1);
tmp_fft(abs(tmp_fft) < 0.002*max(abs(tmp_fft))) = 0;
tmp_fft(tmp_fft_period > hours(20) & tmp_fft_period < hours(28)) = 0;
yLambda_diff_smooth = real(ifft([tmp_fft; conj(wrev(tmp_fft(2:end)))])) + mean(yLambda_diff);
% Then try to find the optimal offset
tmp_offset = mean(yLambda_diff_obs-interp1(x_val, yLambda_diff_smooth, x_val_obs), 'omitnan');
yLambda_diff_smooth = yLambda_diff_smooth + tmp_offset;
clear tmp_*;

fig = figure(2); clf;
fig.Position(1) = 250;
fig.Position(3:4) = Config.get_figure_size(2);
ax1 = axes(fig, 'Position', [0.07, 0.56, 0.9, 0.40]);
ax2 = axes(fig, 'Position', [0.07, 0.08, 0.9, 0.40]);

zoom_dt_start = datetime('2023-03-14');
zoom_dt_end = datetime('2024-03-15');
zoom_idx = x_val >= zoom_dt_start & x_val < zoom_dt_end;
zoom_idx_obs = x_val_obs >= zoom_dt_start & x_val_obs < zoom_dt_end;

h_line1 = plot(ax1, x_val_obs(zoom_idx_obs), yLambda_diff_obs(zoom_idx_obs), '.');
h_line1.Color = Config.COLOR_PALETTE(1,:);
h_line1.MarkerSize = 9;
set(ax1, Config.AX_BASE_STYLE{:});
configure_datetime_axis(ax1);

h_line2 = plot(ax2, x_val, yLambda_diff_smooth, '-', ...
    x_val_obs, yLambda_diff_obs, '.');
h_line2(1).Color = [0,0,0,.3];
h_line2(2).Color = Config.COLOR_PALETTE(1,:);
set(ax2, Config.AX_BASE_STYLE{:});
configure_datetime_axis(ax2);

annotate_zoom_range([ax1, ax2]);

%% Predict
% Only using synodic period 29.530589 days
dt0 = datetime('2019-12-26 14:08:15') + seconds(0.2);
new_moons = dt0 + days(29.530589) * (1:1000)';
