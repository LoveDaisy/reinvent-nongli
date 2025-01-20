function [t_ds, varargout] = downsample_data(t, dt, varargin)
% SYNTAX:
%   [t_ds, ...] = downsample_data(t, dt, ...)
% INPUTS:
%   t:          datetime array
%   dt:         datetime duration. The downsampled time interval

% Check whether the input t is evenly spaced
dt0 = t(2) - t(1);
if ~all(diff(t) == dt0)
    error('The input datetime array is not evenly spaced.');
end

% Calculate the downsample factor
downsample_facotr = round(dt / dt0);   % dt should be a multiple of dt0
if downsample_facotr <= 1
    error('The downsample factor should be greater than or equal to 1.');
end

% Downsample the datetime array
t_ds = t(1:downsample_facotr:end);

% Downsample the other variables
data_cnt = length(varargin);
varargout = cell(1, data_cnt);
for i = 1:data_cnt
    varargout{i} = varargin{i}(1:downsample_facotr:end);
end
end