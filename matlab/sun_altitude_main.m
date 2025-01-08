clear; close all; clc;

config.export_image = false;

sun_data = read_data('ephemeris-sun-Az_Alt');

%% Sun altitude 1day
fig = figure(1); clf;
fig.Position(1) = 200;
fig.Position(3:4) = Config.FIG_SIZE;
ax = axes(fig, 'Position', [0.07, 0.1, 0.9, 0.85]);
plot_sun_altitude(ax, sun_data, [datetime('2020-07-05'), datetime('2020-07-06')]);
if config.export_image
    saveas(fig, '../img/sun_altitude_1day.png');
end

%% Sun altitude 6days
fig = figure(2); clf;
fig.Position(1) = 300;
fig.Position(3:4) = Config.FIG_SIZE;
ax = axes(fig, 'Position', [0.07, 0.1, 0.9, 0.85]);
plot_sun_altitude(ax, sun_data, [datetime('2020-07-01'), datetime('2020-07-07')]);
if config.export_image
    saveas(fig, '../img/sun_altitude_6days.png');
end
