clear; close all; clc;

config.export_image = false;

% Read data and preprocess
raw_eph_data = read_data('ephemeris-moon-Az_Alt');
phase_data = cellfun(@(x)str2double(x(1:end-1)), raw_eph_data.Phase);
t_data = raw_eph_data.("Date and Time");

t_start = datetime('2022-06-01 00:00:00');
t_end = datetime('2024-01-02 00:00:00');

%% Phase Plot
fig = figure(1); clf;
fig.Position(1) = 50;
fig.Position(3:4) = Config.FIG_SIZE;
ax = axes(fig, 'Position', [0.07, 0.1, 0.9, 0.85]);

plot_moon_phase(ax, raw_eph_data, [t_start, t_end]);
ax.YLim = [0, 103];
ax.YTick = [0, 25, 50, 75, 100];
xlabel(ax, 'Date', 'FontSize', Config.AX_LBL_FONTSIZE);
ylabel(ax, 'Phase (%)', 'FontSize', Config.AX_LBL_FONTSIZE);

if config.export_image
    saveas(fig, '../img/synodic_curve_20months.png');
end

%% Phase Plot (with peaks and intervals)
fig = figure(2); clf;
fig.Position(1) = 150;
fig.Position(3:4) = Config.get_figure_size(2);
ax1 = axes(fig, 'Position', [0.07, 0.56, 0.9, 0.40]);
ax2 = axes(fig, 'Position', [0.07, 0.08, 0.9, 0.40]);

ax1.YLim = [0, 103];
ax1.YTick = [0, 25, 50, 75, 100];
plot_moon_phase(ax1, raw_eph_data, [datetime('2022-02-01'), datetime('2024-02-02')]);
ax1.XLabel.String = [];
ylabel(ax1, 'Phase (%)', 'FontSize', Config.AX_LBL_FONTSIZE);

ax2.YLim = [0, 103];
ax2.YTick = [0, 25, 50, 75, 100];
plot_moon_phase(ax2, raw_eph_data, [datetime('2022-07-10'), datetime('2023-03-29')], ...
    'ShowPeaks', true, 'ShowPeakIntervals', true, 'PeakDir', 'both', 'OffsetArrow', 30, 'OffsetText', 35);
xlabel(ax2, 'Date', 'FontSize', Config.AX_LBL_FONTSIZE);
ylabel(ax2, 'Phase (%)', 'FontSize', Config.AX_LBL_FONTSIZE);

annotate_zoom_range([ax1, ax2]);

if config.export_image
    saveas(fig, '../img/synodic_intervals.png');
end

%% Spectrum Analysis (FFT + MUSIC)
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

% Plot
fig = figure(3); clf;
fig.Position(1:2) = [50, 50];
fig.Position(3:4) = Config.FIG_SIZE;
ax = axes(fig, 'Position', [0.07, 0.1, 0.9, 0.85]);
ax_inset = axes(fig, 'Position', [0.14, 0.45, 0.31, 0.45]);

period_lim = [8, 37];

% FFT
[T_fft, y_fft, h_fft] = plot_spectrum(ax, data_x_ds, data_y_ds);
h_fft{1}.Marker = 'o';
h_fft{1}.MarkerSize = 5;

[T_fft_zp, y_fft_zp, h_fft_zp] = plot_spectrum(ax, data_x_ds, data_y_ds,...
    'FitPeak', true, 'SpectrumFunc', @compute_fft_spectrum, 'SpectrumArgs', ...
    {'PeriodLim', period_lim, 'Window', 'none', 'ZeroPaddingFactor', 50, 'ZeroPaddingToPower2', true});
h_fft_zp{1}.Color = Config.COLOR_PALETTE(2, :);

% MUSIC
[T_music, y_music, h_music, h_ref] = plot_spectrum([ax, ax_inset], data_x_ds, data_y_ds, 'Reference', ref_period, ...
    'FitPeak', true, 'SpectrumFunc', @compute_music_spectrum, 'SpectrumArgs', ...
    {[period_lim(1):.02:period_lim(2), 9.6:.001:10, 14:.001:16, 27:.001:27.5, 32:.001:32.5, 29.5:.0001:29.6], ...
    'NoiseSubspace', 5, 'ScaleFactor', 1.3e-3});
h_music{1}.Color = Config.COLOR_PALETTE(3,:);
h_music{2}.Color = Config.COLOR_PALETTE(3,:);

% find peaks
[~, idx] = findpeaks(h_music{1}.YData, 'MinpeakHeight', 5000, 'SortStr', 'ascend');
T_music_harmonics = zeros(length(idx)-1, 1);
y_music_harmonics = zeros(length(idx)-1, 1);
for i = 1:length(idx)-1
    [T_music_harmonics(i), y_music_harmonics(i)] = fit_peak(h_music{1}.XData(idx(i)-2:idx(i)+2), h_music{1}.YData(idx(i)-2:idx(i)+2));
end

legend(ax, [h_fft{1}, h_fft_zp{1}, h_music{1}, h_ref{1}], ...
    {'FFT (basic)', 'FFT (zero-padding)', 'MUSIC', 'True Value'}, ...
    'Location', 'northeast', 'FontSize', Config.AX_LGD_FONTSIZE);
set(ax, Config.AX_BASE_STYLE{:});
ax.XLim = period_lim;
xlabel(ax, 'Period (days)', 'FontSize', Config.AX_LBL_FONTSIZE);

annotate_points(ax, [T_fft, T_fft_zp, T_music], [y_fft, y_fft_zp, y_music], ...
    arrayfun(@(x, y)sprintf(['%.' y 'f days'], x), [T_fft, T_fft_zp, T_music], ['2', '3', '5'], 'UniformOutput', false), ...
    'OffsetX', -1.3, 'OffsetY', 0.3e4);
annotate_points(ax, T_music_harmonics, y_music_harmonics, {}, 'OffsetX', -.2, 'OffsetY', 1e4);

% Add an inset
set(ax_inset, Config.AX_BASE_STYLE{:});
ax_inset.YTick = [];
ax_inset.XLim = [29.5, 29.56];

if config.export_image
    saveas(fig, '../img/synodic_spectrum_20months.png');
end

