function v_sph = compute_obj_sph_speed(ephemeris_data, varargin)
% INPUTS
%   ephemeris_data:         table, ephemeris data
% OPTIONALS (the same as fft_smooth)
%   'PowerTh':           {0}, scalar, power threshold. Components with power less than this value will be set to zero.
%   'PeriodRanges':      {[]}, n*2 array, period ranges. Components with periods in these ranges will be set to zero.

[data_t, data_RA, data_Dec] = get_path_data(ephemeris_data);
[v_RA, v_Dec] = compute_sph_velocity(data_t, data_RA, data_Dec);
v_sph = sqrt(v_RA.^2 + v_Dec.^2);

if ~isempty(varargin)
    v_sph = fft_smooth(data_t, v_sph, varargin{:});
end
end