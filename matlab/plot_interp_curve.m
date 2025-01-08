function [h_curve, h_marker] = plot_interp_curve(ax, x, y, varargin)
% INPUTS
%   ax:     axes object
%   x:      x data
%   y:      y data
% OPTIONALS
%   'InterpSamples':     number of samples for interpolation. Default is 50.
%   'InterpMethod':      interpolation method. Default is 'spline'.

% Parse optional arguments
p = inputParser;
addParameter(p, 'InterpSamples', 50, @isnumeric);
addParameter(p, 'InterpMethod', 'spline', @ischar);
parse(p, varargin{:});

interp_x = linspace(min(x), max(x), p.Results.InterpSamples);
interp_y = interp1(x, y, interp_x, p.Results.InterpMethod);

h_curve = plot(ax, interp_x, interp_y, Config.REGULAR_LINE_STYLE{:});
h_marker = plot(ax, x, y, Config.REGULAR_MARKER_STYLE{:});
end