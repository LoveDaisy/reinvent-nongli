function annotate_line_segment(ax, x, y, varargin)
% INPUTS:
%   ax:         axes handle
%   x:          [x1, x2, x3, ...] x coordinate, in axis unit
%   y:          [y1, y2, y3, ...] y coordinate, in axis unit
% OPTIONALS:
%   'OffsetArrow':  offset for arrow, in axis unit, measured from the reference line
%   'OffsetText':   offset for text, in axis unit, measured from the reference line
%   'MajorColor':   major color, used for line, arrow and text
%   'MinorColor':   minor color, used for annotation (dashed lines)
%   'Text':         text to be displayed. If not empty, 'TextFormatFunc' will be ignored.
%   'TextInterpreter':  text interpreter, default is 'tex'
%   'TextFormatFunc':   text format function, default is @(x)sprintf('%.2f', x)

% Parse optional arguments
p = inputParser;
addParameter(p, 'OffsetArrow', 0.1, @isnumeric);
addParameter(p, 'OffsetText', 0.1, @isnumeric);
addParameter(p, 'MajorColor', [0, 0, 0], @isnumeric);
addParameter(p, 'MinorColor', [0.5, 0.5, 0.5], @isnumeric);
addParameter(p, 'Text', {}, @iscell);
addParameter(p, 'TextInterpreter', 'tex', @ischar);
addParameter(p, 'TextFormatFunc', @(x, y)sprintf('%.2f', norm([diff(x), diff(y)])), @(x)isa(x, 'function_handle'));
parse(p, varargin{:});

% Get axis limits and position
ax_next = ax.NextPlot;

txt_list = p.Results.Text;
if isempty(txt_list)
    txt_list = arrayfun(@(i)p.Results.TextFormatFunc(x(i:i+1), y(i:i+1)), 1:length(x) - 1, 'UniformOutput', false);
end
txt_style = {'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ... 
    'Color', p.Results.MajorColor, 'BackgroundColor', [1,1,1,0.8], 'FontSize', Config.AX_LGD_FONTSIZE, ...
    'Interpreter', p.Results.TextInterpreter};
line_style = {'Color', p.Results.MinorColor, 'LineWidth', 2.0, 'LineStyle', '--'};
arrow_style = {'color', p.Results.MajorColor, 'linewidth', 1.0, ...
    'Head1Style', 'plain', 'Head1Width', 7, 'Head2Style', 'plain', 'Head2Width', 7};

fig = ax.Parent;
ax.NextPlot = 'add';
% Check the orientation of the line segment: horizontal or vertical.
if abs(x(end) - x(1)) > abs(y(end) - y(1))
    % Horizontal case
    % Plot the annotation lines (dashed lines)
    for i = 1:length(x)
        plot(ax, [x(i), x(i)], [0, p.Results.OffsetArrow * 1.25] + y(i), '-', line_style{:});
    end
    % Add double arrow annotation in each interval.
    for i = 1:length(x) - 1
        [ant_x, ant_y] = convert_coord_ax_to_fig(ax, [x(i), x(i+1)], [y(i), y(i)] + p.Results.OffsetArrow);
        annotation(fig, 'doublearrow', ant_x, ant_y, arrow_style{:});
        text(ax, mean([x(i), x(i+1)]), p.Results.OffsetText + y(i), txt_list{i}, txt_style{:});
    end
else
    % Vertical case
    % Plot the annotation lines (dashed lines)
    for i = 1:length(y)
        plot(ax, [0, p.Results.OffsetArrow * 1.25] + x(i), [1, 1] * y(i), '-', line_style{:});
    end
    % Add double arrow annotation in each interval.
    for i = 1:length(y) - 1
        [ant_x, ant_y] = convert_coord_ax_to_fig(ax, [x(i), x(i)] + p.Results.OffsetArrow, [y(i), y(i+1)]);
        annotation(fig, 'doublearrow', ant_x, ant_y, arrow_style{:});
        text(ax, p.Results.OffsetText + x(i), mean([y(i), y(i+1)]), txt_list{i}, txt_style{:});
    end
end

ax.NextPlot = ax_next;
end