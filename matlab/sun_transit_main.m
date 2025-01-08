clear; close all; clc;

config.export_image = false;

sun_rts_data = read_data('RTS-sun');

%% Sun transit zoom out.
n_plots = 3;
fig = figure(1); clf;
fig.Position(1) = 200;
fig.Position(3:4) = Config.get_figure_size(n_plots);
ax1 = axes(fig, 'Position', [0.07, 0.70, 0.9, 0.27]);
ax2 = axes(fig, 'Position', [0.07, 0.375, 0.9, 0.27]);
ax3 = axes(fig, 'Position', [0.07, 0.06, 0.9, 0.27]);
ax_list = [ax1, ax2, ax3];

plot_sun_transit(ax1, sun_rts_data, [datetime('2020-07-05'), datetime('2020-08-06')]);
plot_sun_transit(ax2, sun_rts_data, [datetime('2020-07-01'), datetime('2021-07-01')]);
plot_sun_transit(ax3, sun_rts_data, [datetime('2020-01-01'), datetime('2025-01-01')]);
configure_zoom_range(ax_list);
ax1.XLabel.String = [];
ax2.XLabel.String = [];

if config.export_image
    saveas(fig, '../img/sun_transit_zoom_out.png');
end

%% Sun transit valleys1.
fig = figure(2); clf;
fig.Position(1) = 300;
fig.Position(3:4) = Config.FIG_SIZE;
ax = axes(fig, 'Position', [0.07, 0.1, 0.9, 0.85]);
ax.NextPlot = 'add';
[~, dt, alt] = plot_sun_transit(ax, sun_rts_data, [datetime('2020-07-01'), datetime('2024-01-01')]);

[valley_val, valley_idx] = findpeaks(-alt);
valley_val = -valley_val;
valley_dt = dt(valley_idx);
plot(ax, valley_dt, valley_val, 'o', 'MarkerSize', 8, 'MarkerFaceColor', Config.COLOR_PALETTE(2, :), ...
    'MarkerEdgeColor', 'none', 'LineWidth', 1.2);

ant_options = {'OffsetArrow', 13, 'OffsetText', 15.5, 'textformatfunc', @(x,y)sprintf('%d days', round(days(diff(x))))};
annotate_line_segment(ax, valley_dt, valley_val, ant_options{:});

if config.export_image
    saveas(fig, '../img/sun_transit_valleys_3years.png');
end

%% Sun transit valleys2.
fig = figure(3); clf;
fig.Position(1) = 400;
fig.Position(3:4) = Config.get_figure_size(2);
ax1 = axes(fig, 'Position', [0.07, 0.56, 0.9, 0.40]);
ax2 = axes(fig, 'Position', [0.07, 0.08, 0.9, 0.40]);

[~, dt1, alt1] = plot_sun_transit(ax1, sun_rts_data, [datetime('2020-07-01'), datetime('2024-07-01')]);
[~, dt2, alt2] = plot_sun_transit(ax2, sun_rts_data, [datetime('2015-10-10'), datetime('2025-01-01')]);
configure_zoom_range([ax1, ax2]);
ax1.XLabel.String = [];

ant_options = {'OffsetArrow', 16, 'OffsetText', 18, 'textformatfunc', @(x,y)sprintf('%d days', round(days(diff(x))))};

[valley_val, valley_idx] = findpeaks(-alt1);
valley_val = -valley_val;
valley_dt = dt1(valley_idx);
ax1.NextPlot = 'add';
plot(ax1, valley_dt, valley_val, 'o', 'MarkerSize', 8, 'MarkerFaceColor', Config.COLOR_PALETTE(2, :), ...
    'MarkerEdgeColor', 'none', 'LineWidth', 1.2);
annotate_line_segment(ax1, valley_dt, valley_val, ant_options{:});

[valley_val, valley_idx] = findpeaks(-alt2);
valley_val = -valley_val;
valley_dt = dt2(valley_idx);
ax2.NextPlot = 'add';
plot(ax2, valley_dt, valley_val, 'o', 'MarkerSize', 8, 'MarkerFaceColor', Config.COLOR_PALETTE(2, :), ...
    'MarkerEdgeColor', 'none', 'LineWidth', 1.2);
annotate_line_segment(ax2, valley_dt, valley_val, ant_options{:});

if config.export_image
    saveas(fig, '../img/sun_transit_valleys_10years.png');
end
