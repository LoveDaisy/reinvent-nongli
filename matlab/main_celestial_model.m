clear; close all; clc;

config.export_image = false;

% Read data
moon_eph_data = read_data('ephemeris-moon');
sun_eph_data = read_data('ephemeris-sun');

t0 = datetime('2019-12-26 14:06:50');   % eclipse time

% Fit Baidao and Huangdao axes.
% Each column is a basis vector.
[~, sun_RA, sun_Dec] = get_path_data(sun_eph_data, 'TimeRange', t0 + [-days(185), days(185)]);
huangdao_axes = fit_great_circle(sun_RA, sun_Dec);
[~, moon_RA, moon_Dec] = get_path_data(moon_eph_data, 'TimeRange', t0 + [-days(15), days(15)]);
baidao_axes = fit_great_circle(moon_RA, moon_Dec);

%% Ground truth
t_range = [datetime('2019-01-01'), datetime('2022-01-01')];
dt = minutes(10);
t = (t_range(1):dt:t_range(2))';

[~, sun_RA, sun_Dec] = get_path_data(sun_eph_data, 'TimeRange', t_range, 'SampleT', t);
[~, moon_RA, moon_Dec] = get_path_data(moon_eph_data, 'TimeRange', t_range, 'SampleT', t);
sun_xyz_gt = convert_sph_to_xyz([sun_RA, sun_Dec]);
moon_xyz_gt = convert_sph_to_xyz([moon_RA, moon_Dec]);
sun_hd_gt = convert_xyz_to_sph(sun_xyz_gt, 'SphAxes', huangdao_axes, 'Unwrap', true);
moon_bd_gt = convert_xyz_to_sph(moon_xyz_gt, 'SphAxes', baidao_axes, 'Unwrap', true);
clear x y z moon_RA moon_Dec sun_RA sun_Dec v_RA v_Dec;
clear tmp_*;

[t_shuo_gt, t_wang_gt] = find_shuowang_time(t, sun_xyz_gt, moon_xyz_gt);

%% Zero-order approximation
[sun_param_0, moon_param_0] = fit_model0(t, huangdao_axes, baidao_axes, sun_xyz_gt, moon_xyz_gt, ...
    'InitialSunParam', 270, 'InitialMoonParam', 200);
[sun_xyz_0, moon_xyz_0] = sun_moon_model0(t, huangdao_axes, baidao_axes, sun_param_0, moon_param_0);
[t_shuo_approx_0, t_wang_approx_0] = find_shuowang_time(t, sun_xyz_0, moon_xyz_0);

sun_hd_approx_0 = convert_xyz_to_sph(sun_xyz_0, 'SphAxes', huangdao_axes, 'Unwrap', true);
moon_bd_approx_0 = convert_xyz_to_sph(moon_xyz_0, 'SphAxes', baidao_axes, 'Unwrap', true);

% Display repdict results and errors.
tmp_shuowang_gt = sort([t_shuo_gt; t_wang_gt]);
tmp_shuowang_approx_0 = sort([t_shuo_approx_0; t_wang_approx_0]);
tmp_event_name = {'shuo', 'wang'};
for i = 1:length(tmp_shuowang_gt)
    % The format is like:
    %   |  id  | time gt             | time model          |  error    | event       |
    %   |  02  | 2020-01-11 04:48:39 | 2020-01-10 17:53:55 | +00:00:00 | wang        |
    tmp_err = tmp_shuowang_approx_0(i) - tmp_shuowang_gt(i);
    tmp_err_str = string(tmp_err, 'hh:mm:ss');
    if tmp_err >= 0
        tmp_err_str = sprintf('+%s', tmp_err_str);
    end
    fprintf('|  %02d  | %s | %s | %s | %s        |\n', i, ...
        string(tmp_shuowang_gt(i), 'yyyy-MM-dd HH:mm:ss'), string(tmp_shuowang_approx_0(i), 'yyyy-MM-dd HH:mm:ss'), ...
        tmp_err_str, ...
        tmp_event_name{mod(i-1,2)+1});
end
fprintf('\n');
clear tmp_*;

%% First-order approximation
[sun_param_1, moon_param_1] = fit_model1(t, huangdao_axes, baidao_axes, sun_xyz_gt, moon_xyz_gt, ...
    'InitialSunParam', [0.035, 90, sun_param_0.lon0], ...
    'InitialMoonParam', [1.3, 100, moon_param_0.lon0]);
[sun_xyz_1, moon_xyz_1] = sun_moon_model1(t, huangdao_axes, baidao_axes, sun_param_1, moon_param_1);
[t_shuo_approx_1, t_wang_approx_1] = find_shuowang_time(t, sun_xyz_1, moon_xyz_1);

sun_hd_approx_1 = convert_xyz_to_sph(sun_xyz_1, 'SphAxes', huangdao_axes, 'Unwrap', true);
moon_bd_approx_1 = convert_xyz_to_sph(moon_xyz_1, 'SphAxes', baidao_axes, 'Unwrap', true);

% Display repdict results and errors.
tmp_shuowang_gt = sort([t_shuo_gt; t_wang_gt]);
tmp_shuowang_approx_1 = sort([t_shuo_approx_1; t_wang_approx_1]);
tmp_event_name = {'shuo', 'wang'};
for i = 1:length(tmp_shuowang_gt)
    % The format is like:
    %   |  id  | time gt             | time model          | error    | event       |
    %   |  02  | 2020-01-11 04:48:39 | 2020-01-10 17:53:55 | 00:00:00 | wang        |
    tmp_err = tmp_shuowang_approx_1(i) - tmp_shuowang_gt(i);
    tmp_err_str = string(tmp_err, 'hh:mm:ss');
    if tmp_err >= 0
        tmp_err_str = sprintf('+%s', tmp_err_str);
    end
    fprintf('|  %02d  | %s | %s | %s | %s        |\n', i, ...
        string(tmp_shuowang_gt(i), 'yyyy-MM-dd HH:mm:ss'), string(tmp_shuowang_approx_1(i), 'yyyy-MM-dd HH:mm:ss'), ...
        tmp_err_str, ...
        tmp_event_name{mod(i-1,2)+1});
end
fprintf('\n');
clear tmp_*;

%% Plot sun position error
sun_pos_err_0 = acosd(dot(sun_xyz_gt, sun_xyz_0, 2));
sun_pos_err_1 = acosd(dot(sun_xyz_gt, sun_xyz_1, 2));
sun_pos_err_0 = fft_smooth(t, sun_pos_err_0, 'PowerTh', 0.001, 'PeriodRanges', hours([2, 14; 20, 35; 40, 80]));
sun_pos_err_1 = fft_smooth(t, sun_pos_err_1, 'PowerTh', 0.001, 'PeriodRanges', hours([2, 14; 20, 35; 40, 80]));
fig = figure(3); clf;
fig.Position(1:2) = [50, 50];
fig.Position(3:4) = Config.FIG_SIZE;
ax = axes(fig, 'Position', [0.07, 0.1, 0.9, 0.85]);
h_line = plot(ax, t, sun_pos_err_0*0.1, t, sun_pos_err_1);
ax.YLim = ax.YLim + [-0.01, 0.01];
configure_datetime_axis(ax);

set(h_line(1), Config.REGULAR_LINE_STYLE{:});
set(h_line(2), Config.REGULAR_LINE_STYLE{:});
h_line(2).Color = Config.COLOR_PALETTE(2,:);

legend(ax, h_line, {'Zero-order Model (x0.1)', 'First-order Model'}, 'FontSize', Config.AX_LGD_FONTSIZE);
ylabel(ax, 'Position Error (degree)', 'FontSize', Config.AX_LBL_FONTSIZE);
xlabel(ax, 'Datetime', 'FontSize', Config.AX_LBL_FONTSIZE);

if config.export_image
    saveas(fig, '../img/sun_position_error.png');
end

%% Plot moon position error
moon_pos_err_0 = acosd(dot(moon_xyz_gt, moon_xyz_0, 2));
moon_pos_err_1 = acosd(dot(moon_xyz_gt, moon_xyz_1, 2));
moon_pos_err_0 = fft_smooth(t, moon_pos_err_0, 'PowerTh', 0.001, 'PeriodRanges', hours([2, 35]));
moon_pos_err_1 = fft_smooth(t, moon_pos_err_1, 'PowerTh', 0.001, 'PeriodRanges', hours([2, 35]));
fig = figure(4); clf;
fig.Position(1:2) = [250, 50];
fig.Position(3:4) = Config.get_figure_size(2);
ax1 = axes(fig, 'Position', [0.07, 0.56, 0.9, 0.40]);
ax2 = axes(fig, 'Position', [0.07, 0.08, 0.9, 0.40]);

tmp_sel = t >= t0 - days(120) & t <= t0 + days(120);
h_line = plot(ax1, t(tmp_sel), moon_pos_err_0(tmp_sel), t(tmp_sel), moon_pos_err_1(tmp_sel));
ax1.YLim = ax1.YLim + [-0.2, 0.2];
configure_datetime_axis(ax1);
set(h_line(1), Config.REGULAR_LINE_STYLE{:});
set(h_line(2), Config.REGULAR_LINE_STYLE{:});
h_line(2).Color = Config.COLOR_PALETTE(2,:);
legend(ax1, h_line, {'Zero-order Model', 'First-order Model'}, 'FontSize', Config.AX_LGD_FONTSIZE);
ylabel(ax1, 'Position Error (degree)', 'FontSize', Config.AX_LBL_FONTSIZE);

h_line = plot(ax2, t, moon_pos_err_0, t, moon_pos_err_1);
ax2.YLim = ax2.YLim + [-0.2, 0.2];
configure_datetime_axis(ax2);
set(h_line(1), Config.REGULAR_LINE_STYLE{:});
set(h_line(2), Config.REGULAR_LINE_STYLE{:});
h_line(2).Color = Config.COLOR_PALETTE(2,:);
ylabel(ax2, 'Position Error (degree)', 'FontSize', Config.AX_LBL_FONTSIZE);
xlabel(ax2, 'Datetime', 'FontSize', Config.AX_LBL_FONTSIZE);

annotate_zoom_range([ax1, ax2]);
legend(ax2, h_line, {'Zero-order Model', 'First-order Model'}, 'FontSize', Config.AX_LGD_FONTSIZE);

if config.export_image
    saveas(fig, '../img/moon_position_error.png');
end
