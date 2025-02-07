clear; close all; clc;

config.export_image = false;

% Read data
moon_eph_data = read_data('ephemeris-moon');
sun_eph_data = read_data('ephemeris-sun');

t0 = datetime('2019-12-26 14:08:15');   % eclipse time

% Fit Baidao and Huangdao axes.
% Each column is a basis vector.
[baidao_axes, huangdao_axes] = fit_hd_bd(t0, sun_eph_data, moon_eph_data);

%% Ground truth
t_range = [datetime('2019-01-01 00:00:00'), datetime('2021-09-20 00:00:00')];
dt = minutes(60);
t = (t_range(1):dt:t_range(2))';

moon_data = moon_eph_data(moon_eph_data.("Date and Time") >= t_range(1) & moon_eph_data.("Date and Time") <= t_range(2),:);
sun_data = sun_eph_data(sun_eph_data.("Date and Time") >= t_range(1) & sun_eph_data.("Date and Time") <= t_range(2),:);
[moon_t, moon_RA, moon_Dec] = get_path_data(moon_data);
moon_RA = interp1(moon_t, moon_RA, t, 'spline');
moon_Dec = interp1(moon_t, moon_Dec, t, 'spline');
[sun_t, sun_RA, sun_Dec] = get_path_data(sun_data);
sun_RA = interp1(sun_t, sun_RA, t, 'spline');
sun_Dec = interp1(sun_t, sun_Dec, t, 'spline');
[x, y, z] = sph2cart(deg2rad(moon_RA), deg2rad(moon_Dec), 1);
moon_xyz_gt = [x, y, z];
[x, y, z] = sph2cart(deg2rad(sun_RA), deg2rad(sun_Dec), 1);
sun_xyz_gt = [x, y, z];
clear x y z moon_t moon_RA moon_Dec sun_t sun_RA sun_Dec;

[t_shuo_gt, t_wang_gt] = find_shuowang_time(t, sun_xyz_gt, moon_xyz_gt);

%% Zero-order approximation
[sun_param_0, moon_param_0] = fit_model0(t, huangdao_axes, baidao_axes, sun_xyz_gt, moon_xyz_gt, ...
    'InitialGuess', [275, 275]);
[sun_xyz_0, moon_xyz_0] = sun_moon_model0(t, huangdao_axes, baidao_axes, sun_param_0, moon_param_0);
[t_shuo_approx_0, t_wang_approx_0] = find_shuowang_time(t, sun_xyz_0, moon_xyz_0);

%% First-order approximation
[sun_param_1, moon_param_1] = fit_model1(t, huangdao_axes, baidao_axes, sun_xyz_gt, moon_xyz_gt, ...
    'InitialGuess', [0.035, 0, sun_param_0.lon0, 1.3, 0, moon_param_0.lon0]);
[sun_xyz_1, moon_xyz_1] = sun_moon_model1(t, huangdao_axes, baidao_axes, sun_param_1, moon_param_1);
[t_shuo_approx_1, t_wang_approx_1] = find_shuowang_time(t, sun_xyz_1, moon_xyz_1);
