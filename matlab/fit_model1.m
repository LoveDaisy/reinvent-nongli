function [sun_param, moon_param] = fit_model1(t, huangdao_axes, baidao_axes, dist_sun_moon_gt, varargin)
% INPUTS:
%   t:                  datetime array
%   huangdao_axes:      3*3 matrix, axes of Huangdao frame. Each column is a basis vector.
%   baidao_axes:        3*3 matrix, axes of Baidao frame. Each column is a basis vector.
%   dist_sun_moon_gt:   ground truth of the (angular) distance between the sun and the moon.
% OPTIONALS:
%   'InitialGuess':     1*6 vector, initial guess of the parameters of the sun and the moon.
%                       Default: [0.035, 0, 0, 1.3, 0, 0]

% Parse optional arguments
p = inputParser;
addParameter(p, 'InitialGuess', [0.035, 0, 0, 1.3, 0, 0], @isnumeric);
parse(p, varargin{:});

% Fit the first-order model
x0 = p.Results.InitialGuess;
optim_options = optimset('Display', 'off');
% First we fix x(1:2) and x(4:5) and optimize x(3) and x(6)
x = fminsearch(@(x)err_fun([x0(1:2), x(1), x0(4:5), x(2)], t, huangdao_axes, baidao_axes, dist_sun_moon_gt), ...
    x0([3, 6]), optim_options);
x0([3, 6]) = x;
% Then we optimize x([2, 3, 5, 6]) and fix x(1) and x(4)
x = fminsearch(@(x)err_fun([x0(1), x(1:2), x0(4), x(3:4)], t, huangdao_axes, baidao_axes, dist_sun_moon_gt), ...
    x0([2, 3, 5, 6]), optim_options);
x0([2, 3, 5, 6]) = x;
% Finally we optimize all parameters
x = fminsearch(@(x)err_fun(x, t, huangdao_axes, baidao_axes, dist_sun_moon_gt), x0, optim_options);
x([3, 6]) = mod(x([3, 6]), 360);
sun_param = x(1:3);
moon_param = x(4:6);
end

function e = err_fun(x, t, huangdao_axes, baidao_axes, dist_sun_moon_gt)
[sun_xyz, moon_xyz] = sun_moon_model1(t, huangdao_axes, baidao_axes, x(1:3), x(4:6));
dist_sun_moon = acosd(dot(sun_xyz, moon_xyz, 2));
e = mean((dist_sun_moon - dist_sun_moon_gt).^2);
end