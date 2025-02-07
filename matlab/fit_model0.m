function [sun_param, moon_param] = fit_model0(t, huangdao_axes, baidao_axes, sun_xyz, moon_xyz, varargin)
% INPUTS:
%   t:                  datetime array
%   huangdao_axes:      3*3 matrix, axes of Huangdao frame. Each column is a basis vector.
%   baidao_axes:        3*3 matrix, axes of Baidao frame. Each column is a basis vector.
%   sun_xyz:            Nx3 matrix, ground truth of the position of the sun in Cartesian coordinates.
%   moon_xyz:           Nx3 matrix, ground truth of the position of the moon in Cartesian coordinates.
% OPTIONALS:
%   'InitialSunParam':  scalar, initial guess of the longitudes of the sun. Default: 0.
%   'InitialMoonParam': scalar, initial guess of the longitudes of the moon. Default: 0.

% Parse optional arguments
p = inputParser;
addParameter(p, 'InitialSunParam', 0, @isnumeric);
addParameter(p, 'InitialMoonParam', 0, @isnumeric);
parse(p, varargin{:});

% Fit the zero-order model
fprintf('Fitting the zero-order model...');
x0 = [p.Results.InitialSunParam, p.Results.InitialMoonParam];
optim_options = optimset('Display', 'off');
x = fminsearch(@(x)err_fun(x, t, huangdao_axes, baidao_axes, sun_xyz, moon_xyz), x0, optim_options);
fprintf('done.\n');
sun_param = struct('lon0', x(1));
moon_param = struct('lon0', x(2));
end

function e = err_fun(x, t, huangdao_axes, baidao_axes, sun_xyz_gt, moon_xyz_gt)
sun_param = struct('lon0', x(1));
moon_param = struct('lon0', x(2));
[sun_xyz, moon_xyz] = sun_moon_model0(t, huangdao_axes, baidao_axes, sun_param, moon_param);
e_sun = mean(acosd(dot(sun_xyz, sun_xyz_gt, 2)).^2);
e_moon = mean(acosd(dot(moon_xyz, moon_xyz_gt, 2)).^2);
e = e_sun + e_moon;
end