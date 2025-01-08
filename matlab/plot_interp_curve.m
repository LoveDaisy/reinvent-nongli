function [h_curve, h_marker, varargout] = plot_interp_curve(ax, x, y, varargin)
% INPUTS
%   ax:     axes object
%   x:      x data
%   y:      y data
% OPTIONALS
%   'InterpSamples':     number of samples for interpolation. Default is 50.
%   'InterpMethod':      interpolation method. Default is 'spline'.
%   'ShowPeak':          show peaks. Default is false.
%   'PeakDir':           peak direction. Default is 'max'.

% Parse optional arguments
p = inputParser;
addParameter(p, 'InterpSamples', 50, @isnumeric);
addParameter(p, 'InterpMethod', 'spline', @ischar);
addParameter(p, 'ShowPeak', false, @islogical);
addParameter(p, 'PeakDir', 'max', @(x) any(validatestring(x, {'max', 'min'})));
parse(p, varargin{:});

is_dt = isdatetime(x);

interp_x = linspace(min(x), max(x), p.Results.InterpSamples);
interp_y = interp1(x, y, interp_x, p.Results.InterpMethod);

ax_next = ax.NextPlot;
ax.NextPlot = 'add';
h_curve = plot(ax, interp_x, interp_y, Config.REGULAR_LINE_STYLE{:});
h_marker = plot(ax, x, y, Config.REGULAR_MARKER_STYLE{:});

if p.Results.ShowPeak
    if length(x) > 5
        if strcmp(p.Results.PeakDir, 'max')
            [~, idx] = max(interp_y);
        else
            [~, idx] = min(interp_y);
        end
        yy = interp_y(idx+(-2:2));
        xx = interp_x(idx+(-2:2));
    else
        if strcmp(p.Results.PeakDir, 'max')
            [~, idx] = max(y);
        else
            [~, idx] = min(y);
        end
        yy = y(idx+(-2:2));
        xx = x(idx+(-2:2));
    end
    if is_dt
        xx = days(xx - x(1));
    end
    [x1, y1] = fit_peak(xx, yy);
    if is_dt
        x1 = x(1) + days(x1);
    end
    h_peak = plot(ax, x1, y1, Config.HIGHLIGHT_MARKER_STYLE{:});
    if nargout > 2
        varargout{1} = h_peak;
    end
end
ax.NextPlot = ax_next;
end