function [t_shuo, t_wang] = find_shuowang_time(t, sun_xyz, moon_xyz)
dt = t(2) - t(1);
dist_sun_moon = acosd(dot(sun_xyz, moon_xyz, 2));

% Find the time of Shuo
[~, locs] = findpeaks(-dist_sun_moon, 'MinPeakDistance', 10);
t_shuo = t(locs);
for i = 1:length(locs)
    [tmp_xm, ~] = fit_peak(-2:2, dist_sun_moon(locs(i)-2:locs(i)+2));
    t_shuo(i) = t_shuo(i) + tmp_xm * dt;
end

% Find the time of Wang
[~, locs] = findpeaks(dist_sun_moon, 'MinPeakDistance', 10);
t_wang = t(locs);
for i = 1:length(locs)
    [tmp_xm, ~] = fit_peak(-2:2, dist_sun_moon(locs(i)-2:locs(i)+2));
    t_wang(i) = t_wang(i) + tmp_xm * dt;
end
end