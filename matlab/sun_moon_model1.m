function [sun_pos, moon_pos] = sun_moon_model1(t, hd_axes, bd_axes, sun_param, moon_param, varargin)
% INPUTS:
%   t:              datetime array
%   hd_axes:        3*3 matrix, axes of Huangdao frame. Each column is a basis vector.
%   bd_axes:        3*3 matrix, axes of Baidao frame. Each column is a basis vector.
%   sun_param:      structure, parameters of the sun. {A, B, lon0}. See below.
%   moon_param:     structure, parameters of the moon. {A, B, lon0}. See below.
% OPTIONALS:
%   'OutputFormat': {'Cartesian'}, 'Spherical'. Output format of the positions of the sun and the moon.

% Parse optional arguments
p = inputParser;
addParameter(p, 'OutputFormat', 'Cartesian', @(x)any(validatestring(x, {'Cartesian', 'Spherical'})));
parse(p, varargin{:});

% The model is as follows. The speed of the sun is modeled as a sinusoidal function.
%   v = A * sind(t * 360/T + B) + 360/T
% So the longitude of the sun is then integrated from the speed:
%   lon = A*T/pi * sin(pi * t/T) * sin(pi * t/T + deg2rad(B)) + 360 * t/T + lon0
% where T is the period of the sinusoidal function.
sun_t = (t - t(1)) / days(Constant.T_ANOMALISTIC_YEAR);
sun_lon = sun_param.A * Constant.T_ANOMALISTIC_YEAR / pi * sin(pi*sun_t) .* ...
    sin(pi*sun_t + deg2rad(sun_param.B)) + 360 * (t-t(1))/days(Constant.T_SIDEREAL_YEAR) + sun_param.lon0;
sun_lat = zeros(size(sun_lon));
[x, y, z] = sph2cart(deg2rad(sun_lon), deg2rad(sun_lat), 1);
sun_pos = [x, y, z] * hd_axes';
if strcmpi(p.Results.OutputFormat, 'Spherical')
    [sun_lon, sun_lat, ~] = cart2sph(sun_pos(:,1), sun_pos(:,2), sun_pos(:,3));
    sun_lon = rad2deg(sun_lon);
    sun_lat = rad2deg(sun_lat);
    sun_pos = [sun_lon, sun_lat];
end

% The model is as follows. The speed of the moon is modeled as a sinusoidal function.
%   v = A * sind(t * 360/T_Anomalistic + B) + 360/T_Sidereal
% So the longitude of the moon is then integrated from the speed:
%   lon = A*T_Anom/pi * sin(pi * t/T_Anom) * sin(pi * t/T_Anom + deg2rad(B)) + 360 * t/T_Sider + lon0
% where T is the period of the sinusoidal function.
moon_t = (t - t(1)) / days(Constant.T_ANOMALISTIC_MONTH);
moon_lon = moon_param.A * Constant.T_ANOMALISTIC_MONTH / pi * sin(pi*moon_t) .* ...
    sin(pi*moon_t + deg2rad(moon_param.B)) + 360 * (t-t(1)) / days(Constant.T_SIDEREAL_MONTH) + moon_param.lon0;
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