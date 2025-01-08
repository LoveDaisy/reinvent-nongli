clear; close all; clc;

config.export_image = false;

% Read data and preprocess
fprintf('Reading data...');
raw_data = read_data('ephemeris-moon-Az_Alt');
fprintf('done\n');
phase_data = cellfun(@(x)str2double(x(1:end-1)), raw_data.Phase);
t_data = raw_data.("Date and Time");

t_start = datetime('2022-06-01 00:00:00');
t_end = datetime('2024-01-01 00:00:00');
t_mask = t_data >= t_start & t_data < t_end;

data_t = t_data(t_mask);
dt = data_t(2) - data_t(1);
data_x = days(data_t - dateshift(t_start, 'start', 'day'));
data_y = phase_data(t_mask);

ref_period = 29.530589;

% Downsample
data_t_ds = data_t(1:18:end);
data_x_ds = data_x(1:18:end);
data_y_ds = data_y(1:18:end);

%% Phase Plot
fig = figure(1); clf;
fig.Position(1) = 50;
fig.Position(3:4) = Config.FIG_SIZE;
ax = axes(fig, 'Position', [0.07, 0.1, 0.9, 0.85]);
ax.NextPlot = 'add';

plot(ax, data_t_ds, max(data_y_ds, 8), Config.REGULAR_LINE_STYLE{:});
configure_datetime_axis(ax);
xlabel(ax, 'Date', 'FontSize', Config.AX_LBL_FONTSIZE);
ylabel(ax, 'Phase (%)', 'FontSize', Config.AX_LBL_FONTSIZE);

if config.export_image
    saveas(fig, '../img/synodic_curve_20months.png');
end

%% Spectrum Analysis (FFT + MUSIC)
fig = figure(2); clf;
fig.Position(1:2) = [50, 50];
fig.Position(3:4) = Config.FIG_SIZE;
ax = axes(fig, 'Position', [0.07, 0.1, 0.9, 0.85]);
ax.NextPlot = 'add';

period_lim = [8, 37];

% FFT
[fft_spectrum_power, fft_periods] = compute_fft_spectrum(data_x_ds, data_y_ds);
[y_fft, idx] = max(fft_spectrum_power);
T_fft = fft_periods(idx);

% FFT Zero-padding
[fft_zp_spectrum_power, fft_zp_periods] = compute_fft_spectrum(data_x_ds, data_y_ds, 'PeriodLim', period_lim, ...
    'Window', 'none', 'ZeroPaddingFactor', 50, 'ZeroPaddingToPower2', true);
[~, idx] = max(fft_zp_spectrum_power);
[T_fft_zp, y_fft_zp] = fit_peak(fft_zp_periods(idx-2:idx+2), fft_zp_spectrum_power(idx-2:idx+2));

% MUSIC
[music_spectrum_power, music_periods] = compute_music_spectrum(data_x_ds, data_y_ds, ...
    [period_lim(1):.02:period_lim(2), 9.6:.001:10, 14:.001:16, 27:.001:27.5, 32:.001:32.5, 29.5:.0001:29.6], ...
    'NoiseSubspace', 5);
music_spectrum_power = music_spectrum_power * 1.3e-3;   % Scale for plot
[~, idx] = max(music_spectrum_power);
[T_music, y_music] = fit_peak(music_periods(idx-2:idx+2), music_spectrum_power(idx-2:idx+2));

% find peaks
[~, idx] = findpeaks(music_spectrum_power, 'MinpeakHeight', 5000, 'SortStr', 'ascend');
T_music_harmonics = zeros(length(idx)-1, 1);
y_music_harmonics = zeros(length(idx)-1, 1);
for i = 1:length(idx)-1
    [T_music_harmonics(i), y_music_harmonics(i)] = fit_peak(music_periods(idx(i)-2:idx(i)+2), music_spectrum_power(idx(i)-2:idx(i)+2));
end

% Plot
h_fft = plot(ax, fft_periods, fft_spectrum_power, Config.REGULAR_LINE_STYLE{:});
h_fft.Marker = 'o';
h_fft.MarkerSize = 5;

h_fft_zp = plot(ax, fft_zp_periods, fft_zp_spectrum_power, Config.REGULAR_LINE_STYLE{:});
h_fft_zp.Color = Config.COLOR_PALETTE(2, :);

h_music = plot(ax, music_periods, music_spectrum_power, Config.REGULAR_LINE_STYLE{:});
h_music.Color = Config.COLOR_PALETTE(3,:);

h_ref = plot(ax, [1,1]*ref_period, ax.YLim, 'k--', 'LineWidth', 0.8);

legend(ax, [h_fft, h_fft_zp, h_music, h_ref], ...
    {'FFT (basic)', 'FFT (zero-padding)', 'MUSIC', 'True Value'}, ...
    'Location', 'northeast', 'FontSize', Config.AX_LGD_FONTSIZE);
set(ax, Config.AX_BASE_STYLE{:});
ax.XLim = period_lim;
xlabel(ax, 'Period (days)', 'FontSize', Config.AX_LBL_FONTSIZE);

annotate_points(ax, [T_fft, T_fft_zp, T_music], [y_fft, y_fft_zp, y_music], ...
    arrayfun(@(x, y)sprintf(['%.' y 'f days'], x), [T_fft, T_fft_zp, T_music], ['2', '3', '5'], 'UniformOutput', false), ...
    'OffsetX', -1.3, 'OffsetY', 0.3e4);
annotate_points(ax, T_music_harmonics, y_music_harmonics, {}, 'OffsetX', -.2, 'OffsetY', 1e4);

% Add a inset
ax_inset = axes(fig, 'Position', [0.14, 0.45, 0.31, 0.45]);
ax_inset.NextPlot = 'add';

h_inset_music = plot(ax_inset, music_periods, music_spectrum_power, Config.REGULAR_LINE_STYLE{:});
h_inset_music.Color = Config.COLOR_PALETTE(3,:);

h_inset_ref = plot([1,1]*ref_period, ax_inset.YLim, 'k--', 'LineWidth', 0.8);

set(ax_inset, Config.AX_BASE_STYLE{:});
ax_inset.YTick = [];
ax_inset.XLim = [29.5, 29.56];

if config.export_image
    saveas(fig, '../img/synodic_spectrum_20months.png');
end

%% Moon speed

data_dy = diff(data_y) / 100 * 180 * (days(1) / dt);       % deg/day
data_dy_t = data_t(1:end-1) + 0.5 * dt;

fig = figure(3); clf;
fig.Position(1) = 150;
fig.Position(3:4) = Config.FIG_SIZE;
ax = axes(fig, 'Position', [0.07, 0.1, 0.9, 0.85]);
ax.NextPlot = 'add';

plot(ax, data_dy_t, data_dy, Config.REGULAR_LINE_STYLE{:});
