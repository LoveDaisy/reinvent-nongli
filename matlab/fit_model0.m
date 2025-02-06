function [sun_lon0, moon_lon0] = fit_model0(t, huangdao_axes, baidao_axes, dist_sun_moon_gt, varargin)
% INPUTS:
%   t:                  datetime array
%   huangdao_axes:      3*3 matrix, axes of Huangdao frame. Each column is a basis vector.
%   baidao_axes:        3*3 matrix, axes of Baidao frame. Each column is a basis vector.
%   dist_sun_moon_gt:   ground truth of the (angular) distance between the sun and the moon.
% OPTIONALS:
%   'InitialGuess':     1*2 vector, initial guess of the longitudes of the sun and the moon. Default: [0, 0]

% Parse optional arguments
p = inputParser;
addParameter(p, 'InitialGuess', [0, 0], @isnumeric);
parse(p, varargin{:});

% Fit the zero-order model
x0 = p.Results.InitialGuess;
optim_options = optimset('Display', 'off');
x = fminsearch(@(x)err_fun(x, t, huangdao_axes, baidao_axes, dist_sun_moon_gt), x0, optim_options);
sun_lon0 = x(1);
moon_lon0 = x(2);
end

function e = err_fun(x, t, huangdao_axes, baidao_axes, dist_sun_moon_gt)
[sun_xyz, moon_xyz] = sun_moon_model0(t, huangdao_axes, baidao_axes, x(1), x(2));
dist_sun_moon = acosd(dot(sun_xyz, moon_xyz, 2));
e = mean((dist_sun_moon - dist_sun_moon_gt).^2);
end