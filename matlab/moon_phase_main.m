clear; close all; clc;

config.export_image = false;

moon_data = read_data('ephemeris-moon-Az_Alt');

%% Moon phase 3months
fig = figure(1); clf;
fig.Position(1) = 200;
fig.Position(3:4) = Config.FIG_SIZE;
ax = axes(fig, 'Position', [0.07, 0.1, 0.9, 0.85]);
plot_moon_phase(ax, moon_data, [datetime('2020-07-01'), datetime('2020-10-10')]);
ax.YLim = [0, 103];
ax.YTick = [0, 25, 50, 75, 100];
if config.export_image
    saveas(fig, '../img/moon_phase_3months.png');
end

%% Moon phase 1year
fig = figure(2); clf;
fig.Position(1) = 200;
fig.Position(3:4) = Config.FIG_SIZE;
ax = axes(fig, 'Position', [0.07, 0.1, 0.9, 0.85]);
plot_moon_phase(ax, moon_data, [datetime('2020-10-10'), datetime('2021-10-11')]);
ax.YLim = [0, 103];
ax.YTick = [0, 25, 50, 75, 100];
if config.export_image
    saveas(fig, '../img/moon_phase_1year.png');
end