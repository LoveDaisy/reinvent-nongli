function [v_lambda, v_phi] = compute_sph_velocity(t, lambda, phi)
% INPUTS
%   t:          datetime array. It should be evenly spaced.
%   lambda:     longitude angle, in degrees
%   phi:        latitude angle, in degrees
% OUTPUTS
%   v_lambda:   velocity of longitude angle, in degrees per day
%   v_phi:      velocity of latitude angle, in degrees per day

% Check whether the input t is evenly spaced
dt0 = t(2) - t(1);
if ~all(diff(t) == dt0)
    error('The input datetime array is not evenly spaced.');
end

% The spherical velocity is calculated as:
%   v = v_lambda * e_lambda + v_phi * e_phi,
% where e_lambda and e_phi are the unit vectors in the direction of increasing lambda (east) and phi (north), respectively.
% The unit vectors are given by:
%   e_lambda = [-sin(lambda), cos(lambda), 0]
%   e_phi = [-cos(lambda) * sin(phi), -sin(lambda) * sin(phi), cos(phi)]
% The velocity is given by:
%   v_lambda = d(lambda) / dt * cos(phi)
%   v_phi = d(phi) / dt
% We use spline interpolation to compute the derivatives.
x = days(t - t(1));
v_lambda = ppval(fnder(spline(x, lambda), 1), x) .* cosd(phi);
v_phi = ppval(fnder(spline(x, phi), 1), x);
end