function annotate_points(ax, x, y, txt, varargin)
% INPUTS:
%   ax:         axes handle
%   x:          [x1, x2, x3, ...] x coordinate, in axis unit
%   y:          [y1, y2, y3, ...] y coordinate, in axis unit
%   txt:        text to be displayed
% OPTIONALS:
%   'OffsetX':      offset for x, in axis unit, scalar or n-element array, measured from the target point(s). Default is 0.
%   'OffsetY':      offset for y, in axis unit, scalar or n-element array, measured from the target point(s). Default is 0.

% Parse optional arguments
p = inputParser;
addParameter(p, 'OffsetX', 0, @isnumeric);
addParameter(p, 'OffsetY', 0, @isnumeric);
parse(p, varargin{:});

pts_num = length(x);
if length(y) ~= pts_num
    error('The length of x and y should be the same.');
end

if isscalar(p.Results.OffsetX)
    dx = repmat(p.Results.OffsetX, pts_num, 1);
else
    dx = p.Results.OffsetX;
end
if isscalar(p.Results.OffsetY)
    dy = repmat(p.Results.OffsetY, pts_num, 1);
else
    dy = p.Results.OffsetY;
end

fig = ax.Parent;
ax_next = ax.NextPlot;
ax.NextPlot = 'add';

txt_style = {'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ... 
    'Color', [0, 0, 0], 'BackgroundColor', [1,1,1,0.8], 'FontSize', Config.AX_LGD_FONTSIZE, ...
    'Interpreter', 'tex'};
ax_xlim = ax.XLim;
ax_ylim = ax.YLim;

for i = 1:pts_num
    % Add arrow annotation
    [ant_x, ant_y] = convert_coord_ax_to_fig(ax, [dx(i), 0] + x(i), [dy(i), 0] + y(i));
    annotation(fig, 'arrow', ant_x, ant_y, 'LineWidth', 1.0, ...
        'HeadStyle', 'plain', 'HeadWidth', 7, 'HeadLength', 10);
end
if ~isempty(txt)
    for i = 1:min(pts_num, length(txt))
        if isempty(txt{i})
            continue;
        end
        % Add text annotation
        if dx(i)/diff(ax_xlim) > 1e-2
            txt_style{2} = 'left';
        elseif dx(i)/diff(ax_xlim) < -1e-2
            txt_style{2} = 'right';
        else
            txt_style{2} = 'center';
        end
        if dy(i)/diff(ax_ylim) > 1e-2
            txt_style{4} = 'bottom';
        elseif dy(i)/diff(ax_ylim) < -1e-2
            txt_style{4} = 'top';
        else
            txt_style{4} = 'middle';
        end
        text(ax, x(i) + dx(i), y(i) + dy(i), txt{i}, txt_style{:});
    end
end

ax.NextPlot = ax_next;
end