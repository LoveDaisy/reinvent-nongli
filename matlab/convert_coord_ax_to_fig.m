function [fig_x, fig_y] = convert_coord_ax_to_fig(ax, x, y)
% This function converts the coordinate of a point from the axis to the figure.
% INPUTS
%   ax:             axis object
%   x:              x coordinate, in axis unit
%   y:              y coordinate, in axis unit
% OUTPUTS
%   fig_x:          x coordinate, in figure unit
%   fig_y:          y coordinate, in figure unit

% Get the position of the axis in the figure
ax_pos = tightPosition(ax);
ax_xlim = ax.XLim;
ax_ylim = ax.YLim;

if strcmpi(ax.XScale, 'log')
    x = log10(x);
    ax_xlim = log10(ax_xlim);
end
if strcmpi(ax.YScale, 'log')
    y = log10(y);
    ax_ylim = log10(ax_ylim);
end

fig_x = (x - ax_xlim(1)) / diff(ax_xlim) * ax_pos(3) + ax_pos(1);
fig_y = (y - ax_ylim(1)) / diff(ax_ylim) * ax_pos(4) + ax_pos(2);
end