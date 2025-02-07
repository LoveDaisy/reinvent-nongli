function [hd_axes, bd_axes] = fit_hd_bd(t0, sun_eph_data, moon_eph_data)
[~, data_RA, data_Dec] = get_path_data(moon_eph_data, 'TimeRange', t0 + [-days(15), days(15)]);
bd_axes = fit_great_circle(data_RA, data_Dec);

[~, data_RA, data_Dec] = get_path_data(sun_eph_data, 'TimeRange', t0 + [-days(185), days(185)]);
hd_axes = fit_great_circle(data_RA, data_Dec);
end