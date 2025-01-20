function [h_line, xyz] = plot_sph(ax, az_d, alt_d, varargin)
% SYNTAX
%   [h_line, x, y, z] = plot_sph(ax, az_d, alt_d)
%   [h_line, x, y, z] = plot_sph(ax, az_d, alt_d, r)
% INPUTS
%   ax:             axis object
%   az_d:           azimuth angle, in degrees
%   alt_d:          altitude angle, in degrees
%   r:              radius. It is optional. If it is not provided, the radius is set to 1.

% Convert spherical coordinates to Cartesian coordinates
if nargin < 4
    r = 1;
else
    r = varargin{1};
end

if isscalar(az_d) && isvector(alt_d)
    az_d = repmat(az_d, size(alt_d));
end
if isscalar(alt_d) && isvector(az_d)
    alt_d = repmat(alt_d, size(az_d));
end

[x, y, z] = sph2cart(deg2rad(az_d), deg2rad(alt_d), r);
xyz = [x, y, z];

next_plot = ax.NextPlot;
ax.NextPlot = 'add';
% Plot the spherical coordinates
h_line = plot3(ax, x, y, z, Config.REGULAR_LINE_STYLE{:});
ax.PlotBoxAspectRatio = [1, 1, 1];
ax.NextPlot = next_plot;
end