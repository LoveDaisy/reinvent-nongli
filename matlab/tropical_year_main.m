clear; close all; clc;

config.export_image = false;

% Read data and preprocess
rts_data = read_data('RTS');
sun_altitude = convert_dms_str_to_degree(rts_data.Altitude);
transit_datetime = rts_data.Transit;

date_start = datetime([2014, 11, 1]);
date_end = datetime([2025, 1, 1]);
date_mask = transit_datetime > date_start & transit_datetime < date_end;

select_dates = transit_datetime(date_mask);
select_values = sun_altitude(date_mask);

datetime_origin = dateshift(select_dates(1), 'start', 'day') + hours(12);
% Assumption 1: Data is uniformly sampled (day length is uniform). We use them directly.
data_x = round(days(select_dates - datetime_origin));    % Assume day length is uniform.
data_t = days(data_x) + datetime_origin;
data_y = select_values;
% Assumption 2: Data is not uniformly sampled (day length is NOT uniform). We interpolate them.
% time_data = seconds(select_dates - datetime_origin)/86400;  % Assume day length is NOT uniform. The fraction parts keep.
% data_x = linspace(min(time_data), max(time_data), floor(2.5 * length(time_data)))';
% data_y = interp1(time_data, select_values, data_x);
% data_t = select_dates;

period_lim = [10, 1000];
ref_period = 365.242190;

%% Naive
[vs, v_idx] = findpeaks(-data_y);
vs = -vs;

fig = figure(1); clf;
fig.Position(1) = 50;
fig.Position(3:4) = Config.FIG_SIZE;
ax = axes(fig, 'Position', [0.07, 0.1, 0.9, 0.85]);
ax.NextPlot = 'add';
plot(ax, data_t, data_y, Config.REGULAR_LINE_STYLE{:});
plot(ax, data_t(v_idx), data_y(v_idx), Config.HIGHLIGHT_MARKER_STYLE{:});
ax.XLim = [date_start, date_end];
configure_datetime_axis(ax);
ax.GridLineStyle = '--';
xlabel('Date', 'FontSize', Config.AX_LBL_FONTSIZE);
ylabel('Sun altitude (degree)', 'FontSize', Config.AX_LBL_FONTSIZE);

interval_days = round(diff(data_x(v_idx([1, end]))));
txt = sprintf('$\\displaystyle\\frac{%d\\textrm{ days}}{%d\\textrm{ yeas}} = $ %.3f days/year', ...
    interval_days, length(v_idx) - 1, interval_days / (length(v_idx) - 1));
annotate_line_segment(ax, data_t(v_idx([1,end])), vs([1,end]), ...
    'OffsetArrow', 15, 'OffsetText', 18, ...
    'text', {txt}, 'TextInterpreter', 'latex');

if config.export_image
    saveas(fig, '../img/tropical_naive_10years.png');
end

%% Polyfit around valley
fig = figure(2); clf;
fig.Position(1) = 250;
fig.Position(3:4) = Config.get_figure_size(2);
ax = axes(fig, 'Position', [0.09, 0.09, 0.88, 0.85]);

zoom_idx = v_idx(1) + (-2:2);
[x1, y1] = fit_peak(-2:2, data_y(zoom_idx));
x1 = days(x1) + data_t(v_idx(1));
ax.NextPlot = 'add';
plot_interp_curve(ax, data_t(zoom_idx), data_y(zoom_idx));
plot(ax, x1, y1, Config.HIGHLIGHT_MARKER_STYLE{:});
set(ax, 'XLim', data_t(v_idx(1)) + days([-2.5, 2.5]));
configure_datetime_axis(ax);
ax.GridLineStyle = '--';
ylabel(ax, 'Sun altitude (degree)', 'FontSize', Config.AX_LBL_FONTSIZE);
xlabel(ax, 'Time', 'FontSize', Config.AX_LBL_FONTSIZE);

if config.export_image
    saveas(fig, '../img/valley_interp.png');
end

%% Polyfit
fig = figure(3); clf;
fig.Position(1) = 450;
fig.Position(3:4) = Config.get_figure_size(2);
ax1 = axes(fig, 'Position', [0.07, 0.60, 0.4, 0.32]);
ax2 = axes(fig, 'Position', [0.57, 0.60, 0.4, 0.32]);
ax_full = axes(fig, 'Position', [0.07, 0.08, 0.9, 0.46]);

zoom_idx = v_idx(1) + (-2:2);
[x1, y1] = fit_peak(-2:2, data_y(zoom_idx));
x1 = days(x1) + data_t(v_idx(1));
ax1.NextPlot = 'add';
plot_interp_curve(ax1, data_t(zoom_idx), data_y(zoom_idx));
plot(ax1, x1, y1, Config.HIGHLIGHT_MARKER_STYLE{:});
set(ax1, 'XLim', data_t(v_idx(1)) + days([-2.5, 2.5]));
configure_datetime_axis(ax1);
ax1.GridLineStyle = '--';

zoom_idx = v_idx(end) + (-2:2);
[x2, y2] = fit_peak(-2:2, data_y(zoom_idx));
x2 = days(x2) + data_t(v_idx(end));
ax2.NextPlot = 'add';
plot_interp_curve(ax2, data_t(zoom_idx), data_y(zoom_idx));
plot(ax2, x2, y2, Config.HIGHLIGHT_MARKER_STYLE{:});
set(ax2, 'XLim', data_t(v_idx(end)) + days([-2.5, 2.5]));
configure_datetime_axis(ax2);
ax2.GridLineStyle = '--';

ax_full.NextPlot = 'add';
plot(ax_full, data_t, data_y, Config.REGULAR_LINE_STYLE{:});
plot(ax_full, [x1, x2], [y1, y2], Config.HIGHLIGHT_MARKER_STYLE{:});
configure_datetime_axis(ax_full);
ax_full.GridLineStyle = '--';
ylabel(ax_full, 'Sun altitude (degree)', 'FontSize', Config.AX_LBL_FONTSIZE);
xlabel(ax_full, 'Time', 'FontSize', Config.AX_LBL_FONTSIZE);

configure_zoom_range([ax1, ax_full]);
configure_zoom_range([ax2, ax_full]);
ax1.XAxisLocation = 'top';
ax2.XAxisLocation = 'top';

interval_days = days(x2 - x1);
txt = sprintf('$\\displaystyle\\frac{%.4f\\textrm{ days}}{%d\\textrm{ yeas}} = $ %.5f days/year', ...
    interval_days, length(v_idx) - 1, interval_days / (length(v_idx) - 1));
annotate_line_segment(ax_full, data_t(v_idx([1,end])), vs([1,end]), ...
    'OffsetArrow', 18, 'OffsetText', 22, ...
    'text', {txt}, 'TextInterpreter', 'latex');

if config.export_image
    saveas(fig, '../img/tropical_polyfit_10years.png');
end

%% Basic FFT
fig = figure(4); clf;
fig.Position(1) = 650;
fig.Position(3:4) = Config.FIG_SIZE;
ax = axes(fig, 'Position', [0.07, 0.1, 0.9, 0.85]);
ax.NextPlot = 'add';

[fft_spectrum_power, fft_periods] = compute_fft_spectrum(data_x, data_y);
[y_fft, idx] = max(fft_spectrum_power);
T_fft = fft_periods(idx);
h_fft_basic = plot(ax, fft_periods, fft_spectrum_power, Config.REGULAR_LINE_STYLE{:});
h_fft_basic.Marker = 'o';
h_fft_basic.MarkerSize = 4;

% Reference
h_ref = plot(ax, [1,1]*ref_period, ax.YLim, 'k--', 'LineWidth', 1.2);

set(ax, Config.AX_BASE_STYLE{:});
ax.XScale = 'log';
xlabel('Period (days)', 'FontSize', Config.AX_LBL_FONTSIZE);
legend(ax, [h_fft_basic, h_ref], ...
    {'FFT', 'True Value'}, ...
    'Location', 'best', 'FontSize', Config.AX_LGD_FONTSIZE);

% Add a inset
ax_inset = axes(fig, 'Position', [0.12, 0.32, 0.46, 0.6]);
ax_inset.NextPlot = 'add';
h_inset_fft = plot(ax_inset, fft_periods, fft_spectrum_power, Config.REGULAR_LINE_STYLE{:});
h_inset_fft.Marker = 'o';
h_inset_fft.MarkerSize = 5;

% Reference
plot([1,1]*ref_period, ax.YLim, 'k--', 'LineWidth', 1.2);

set(ax_inset, Config.AX_BASE_STYLE{:});
ax_inset.YTick = [];
ax_inset.XLim = [300, 460];
ax_inset.XScale = 'log';

annotate_points(ax_inset, T_fft, y_fft, ...
    {sprintf('%.3f days', T_fft)}, 'OffsetX', 20);

if config.export_image
    saveas(fig, '../img/tropical_fft_basic_10years.png');
end

%% FFT Zero-padding (+ Window)
fig = figure(5); clf;
fig.Position(1) = 850;
fig.Position(3:4) = Config.FIG_SIZE;
ax = axes(fig, 'Position', [0.07, 0.1, 0.9, 0.85]);
ax.NextPlot = 'add';

h_fft_basic = plot(ax, fft_periods, fft_spectrum_power, Config.REGULAR_LINE_STYLE{:});
h_fft_basic.Marker = 'o';
h_fft_basic.MarkerSize = 4;

[fft_zp_spectrum_power, fft_zp_periods] = compute_fft_spectrum(data_x, data_y, 'PeriodLim', period_lim, ...
    'Window', 'none', 'ZeroPaddingFactor', 50, 'ZeroPaddingToPower2', true);
[fft_zpw_spectrum_power, fft_zpw_periods] = compute_fft_spectrum(data_x, data_y, 'PeriodLim', period_lim, ...
    'Window', 'hann', 'ZeroPaddingFactor', 50, 'ZeroPaddingToPower2', true);
[~, idx] = max(fft_zp_spectrum_power);
[T_fft_zp, y_fft_zp] = fit_peak(fft_zp_periods(idx-2:idx+2), fft_zp_spectrum_power(idx-2:idx+2));
[~, idx] = max(fft_zpw_spectrum_power);
[T_fft_zpw, y_fft_zpw] = fit_peak(fft_zpw_periods(idx-2:idx+2), fft_zpw_spectrum_power(idx-2:idx+2));
h_fft_zp = plot(ax, fft_zp_periods, fft_zp_spectrum_power, Config.REGULAR_LINE_STYLE{:});
h_fft_zp.Color = Config.COLOR_PALETTE(2, :);

plot([1,1]*ref_period, ax.YLim, 'k--', 'LineWidth', 1.2); % Reference

set(ax, Config.AX_BASE_STYLE{:});
ax.XScale = 'log';
ax.XLim = period_lim;
xlabel('Period (days)', 'FontSize', Config.AX_LBL_FONTSIZE);

% Add a inset
ax_inset = axes(fig, 'Position', [0.12, 0.32, 0.5, 0.6]);
ax_inset.NextPlot = 'add';
h_inset_fft = plot(ax_inset, fft_periods, fft_spectrum_power, Config.REGULAR_LINE_STYLE{:});
h_inset_fft.Marker = 'o';
h_inset_fft.MarkerSize = 5;

h_inset_fft_zp = plot(ax_inset, fft_zp_periods, fft_zp_spectrum_power, Config.REGULAR_LINE_STYLE{:});
h_inset_fft_zp.Color = Config.COLOR_PALETTE(2, :);
h_inset_fft_zpw = plot(ax_inset, fft_zpw_periods, fft_zpw_spectrum_power, Config.REGULAR_LINE_STYLE{:});
h_inset_fft_zpw.Color = Config.COLOR_PALETTE(3, :);

h_inset_ref = plot([1,1]*ref_period, ax_inset.YLim, 'k--', 'LineWidth', 0.8);

legend(ax_inset, [h_inset_fft, h_inset_fft_zp, h_inset_fft_zpw, h_inset_ref], ...
    {'FFT (basic)', 'FFT (zero-padding)', 'FFT (zp & hann. win)', 'True Value'}, ...
    'Location', 'east', 'FontSize', Config.AX_LGD_FONTSIZE);
set(ax_inset, Config.AX_BASE_STYLE{:});
ax_inset.XLim = [300, 460];
ax_inset.XScale = 'log';
ax_inset.YTick = [];

annotate_points(ax_inset, [T_fft, T_fft_zp, T_fft_zpw], [y_fft, y_fft_zp, y_fft_zpw], ...
    arrayfun(@(x, y)sprintf(['%.' y 'f days'], x), [T_fft, T_fft_zp, T_fft_zpw], ['2', '3', '4'], 'UniformOutput', false), ...
    'OffsetX', [35, -20, -20]);

if config.export_image
    saveas(fig, '../img/tropical_fft_10years.png');
end

%% Spectrum Analysis (MUSIC)
fig = figure(6); clf;
fig.Position(1:2) = [850, 50];
fig.Position(3:4) = Config.FIG_SIZE;
ax = axes(fig, 'Position', [0.07, 0.1, 0.9, 0.85]);
ax.NextPlot = 'add';

% MUSIC
[music_spectrum_power, music_periods] = compute_music_spectrum(data_x, data_y, [360:.001:370, 300:.1:460], ...
    'NoiseSubspace', 30);
music_spectrum_power = music_spectrum_power * 5.5e-4;   % Scale for plot
[~, idx] = max(music_spectrum_power);
[T_music, y_music] = fit_peak(music_periods(idx-2:idx+2), music_spectrum_power(idx-2:idx+2));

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
    'Location', 'west', 'FontSize', Config.AX_LGD_FONTSIZE);
set(ax, Config.AX_BASE_STYLE{:});
ax.XLim = [300, 460];
xlabel(ax, 'Period (days)', 'FontSize', Config.AX_LBL_FONTSIZE);

annotate_points(ax, [T_fft, T_fft_zp, T_music], [y_fft, y_fft_zp, y_music], ...
    arrayfun(@(x, y)sprintf(['%.' y 'f days'], x), [T_fft, T_fft_zp, T_music], ['2', '3', '5'], 'UniformOutput', false), ...
    'OffsetX', [5, -10, -13], 'OffsetY', [0.3, 0.2, 0.1]*1e4);

% Add a inset
ax_inset = axes(fig, 'Position', [0.64, 0.45, 0.31, 0.45]);
ax_inset.NextPlot = 'add';

h_inset_music = plot(ax_inset, music_periods, music_spectrum_power, Config.REGULAR_LINE_STYLE{:});
h_inset_music.Color = Config.COLOR_PALETTE(3,:);

h_inset_ref = plot([1,1]*ref_period, ax_inset.YLim, 'k--', 'LineWidth', 0.8);

set(ax_inset, Config.AX_BASE_STYLE{:});
ax_inset.YTick = [];
ax_inset.XLim = [365, 365.5];

if config.export_image
    saveas(fig, '../img/tropical_spectrum_10years.png');
end
