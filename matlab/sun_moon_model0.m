function [sun_pos, moon_pos] = sun_moon_model0(t, hd_axes, bd_axes, sun_hd_lon0, moon_bd_lon0, varargin)
% INPUTS
%   t:              datetime array
%   hd_axes:        3*3 matrix, axes of Huangdao frame. Each column is a basis vector.
%   bd_axes:        3*3 matrix, axes of Baidao frame. Each column is a basis vector.
%   sun_hd_lon0:    scalar, initial longitude of the sun in Huangdao frame
%   moon_bd_lon0:   scalar, initial longitude of the moon in Baidao frame
% OPTIONALS:
%   'OutputFormat': {'Cartesian'}, 'Spherical'. Output format of the positions of the sun and the moon.

% Parse optional arguments
p = inputParser;
addParameter(p, 'OutputFormat', 'Cartesian', @(x)any(validatestring(x, {'Cartesian', 'Spherical'})));
parse(p, varargin{:});

sun_lon = sun_hd_lon0 + 360 * (t - t(1)) ./ days(Constant.T_TROPICAL_YEAR);
sun_lat = zeros(size(sun_lon));
[x, y, z] = sph2cart(deg2rad(sun_lon), deg2rad(sun_lat), 1);
sun_pos = [x, y, z] * hd_axes';
if strcmpi(p.Results.OutputFormat, 'Spherical')
    [sun_lon, sun_lat, ~] = cart2sph(sun_pos(:,1), sun_pos(:,2), sun_pos(:,3));
    sun_lon = rad2deg(sun_lon);
    sun_lat = rad2deg(sun_lat);
    sun_pos = [sun_lon, sun_lat];
end

moon_lon = moon_bd_lon0 + 360 * (t - t(1)) ./ days(Constant.T_TROPICAL_MONTH);
moon_lat = zeros(size(moon_lon));
[x, y, z] = sph2cart(deg2rad(moon_lon), deg2rad(moon_lat), 1);
moon_pos = [x, y, z] * bd_axes';
if strcmpi(p.Results.OutputFormat, 'Spherical')
    [moon_lon, moon_lat, ~] = cart2sph(moon_pos(:,1), moon_pos(:,2), moon_pos(:,3));
    moon_lon = rad2deg(moon_lon);
    moon_lat = rad2deg(moon_lat);
    moon_pos = [moon_lon, moon_lat];
end
end