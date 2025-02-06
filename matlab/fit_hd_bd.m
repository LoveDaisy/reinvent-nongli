function [hd_axes, bd_axes] = fit_hd_bd(t0, sun_eph_data, moon_eph_data)
t_start = t0 - days(15);
t_end = t0 + days(15);
moon_data = moon_eph_data(moon_eph_data.("Date and Time") >= t_start & moon_eph_data.("Date and Time") <= t_end,:);
[~, data_RA, data_Dec] = get_path_data(moon_data);
bd_axes = fit_great_circle(data_RA, data_Dec);

t_start = t0 - days(185);
t_end = t0 + days(185);
sun_data = sun_eph_data(sun_eph_data.("Date and Time") >= t_start & sun_eph_data.("Date and Time") <= t_end,:);
[~, data_RA, data_Dec] = get_path_data(sun_data);
hd_axes = fit_great_circle(data_RA, data_Dec);
end