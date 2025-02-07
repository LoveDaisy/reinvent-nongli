function [sun_param, moon_param] = fit_model1(t, huangdao_axes, baidao_axes, sun_xyz, moon_xyz, varargin)
% INPUTS:
%   t:                  datetime array
%   huangdao_axes:      3*3 matrix, axes of Huangdao frame. Each column is a basis vector.
%   baidao_axes:        3*3 matrix, axes of Baidao frame. Each column is a basis vector.
%   sun_xyz:            Nx3 matrix, ground truth of the position of the sun in Cartesian coordinates.
%   moon_xyz:           Nx3 matrix, ground truth of the position of the moon in Cartesian coordinates.
% OPTIONALS:
%   'InitialSunParam':  1*3 vector, initial guess of the parameters of the sun.
%                       Default: [0.035, 0, 0]
%   'InitialMoonParam': 1*3 vector, initial guess of the parameters of the moon.
%                       Default: [1.3, 0, 0]

% Parse optional arguments
p = inputParser;
addParameter(p, 'InitialSunParam', [0.035, 0, 0], @isnumeric);
addParameter(p, 'InitialMoonParam', [1.3, 0, 0], @isnumeric);
parse(p, varargin{:});

% Fit the first-order model
fprintf('Fitting the first-order model...\n');
x0 = [p.Results.InitialSunParam, p.Results.InitialMoonParam];
optim_options = optimset('Display', 'off');
% First we fix x(1:2) and x(4:5) and optimize x(3) and x(6)
fprintf('  phase 1...\n');
x = fminsearch(@(x)err_fun([x0(1:2), x(1), x0(4:5), x(2)], t, huangdao_axes, baidao_axes, sun_xyz, moon_xyz), ...
    x0([3,6]), optim_options);
x0([3,6]) = x;
% Then we optimize x([2,3,5,6]) and fix x([1,4])
fprintf('  phase 2...\n');
x = fminsearch(@(x)err_fun([x0(1), x(1:2), x0(4), x(3:4)], t, huangdao_axes, baidao_axes, sun_xyz, moon_xyz), ...
    x0([2,3,5,6]), optim_options);
x0([2,3,5,6]) = x;
% Finally we optimize all parameters
fprintf('  phase 3...\n');
x = fminsearch(@(x)err_fun(x, t, huangdao_axes, baidao_axes, sun_xyz, moon_xyz), x0, optim_options);
fprintf('done.\n');
x([2,3,5,6]) = mod(x([2,3,5,6]), 360);
sun_param = struct('A', x(1), 'B', x(2), 'lon0', x(3));
moon_param = struct('A', x(4), 'B', x(5), 'lon0', x(6));
end

function e = err_fun(x, t, huangdao_axes, baidao_axes, sun_xyz_gt, moon_xyz_gt)
sun_param = struct('A', x(1), 'B', x(2), 'lon0', x(3));
moon_param = struct('A', x(4), 'B', x(5), 'lon0', x(6));
[sun_xyz, moon_xyz] = sun_moon_model1(t, huangdao_axes, baidao_axes, sun_param, moon_param);
e_sun = mean(acosd(dot(sun_xyz, sun_xyz_gt, 2)).^2);
e_moon = mean(acosd(dot(moon_xyz, moon_xyz_gt, 2)).^2);
e = e_sun + e_moon;
end