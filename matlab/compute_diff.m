function [t, dt, varargout] = compute_diff(t, dt, varargin)
% INPUTS
%   t:          datetime array. It should be evenly spaced.
%   dt:         datetime duration. The time interval for computing the difference.
%               It may not be exactly the same as the time interval of t.
% OUTPUTS
%   t:          datetime array. The final datetime array for computing the difference.
%   dt:         datetime duration. The final time interval for computing the difference.
%               It is a multiple of the time interval of t. It may be different from the input dt.

% Check whether the input t is evenly spaced
dt0 = t(2) - t(1);
if ~all(diff(t) == dt0)
    error('The input datetime array is not evenly spaced.');
end

% Calculate the time shift factor.
ts_factor = round(dt / dt0);
if ts_factor <= 1
    error('The time shift factor should be greater than or equal to 1.');
end
dt = ts_factor * dt0;
t = t(1:end-ts_factor) + dt/2;

% Compute the difference
data_cnt = length(varargin);
varargout = cell(1, data_cnt);
for i = 1:data_cnt
    varargout{i} = varargin{i}((ts_factor+1):end) - varargin{i}(1:end-ts_factor);
end
end