function [data_t, data_RA, data_Dec] = get_path_data(ephemeris_data)
data_t = ephemeris_data.("Date and Time");
data_RA = convert_hms_str_to_degree(ephemeris_data.("RA (J2000)"));
data_Dec = convert_dms_str_to_degree(ephemeris_data.("Dec (J2000)"));
data_RA = rad2deg(unwrap(deg2rad(data_RA)));
end