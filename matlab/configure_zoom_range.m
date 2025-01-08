function configure_zoom_range(ax_list)
ax_num = length(ax_list);
% Find out the x_lim range for all axes
x_lims = repmat(ax_list(1).XLim, ax_num, 1);
for i = 1:ax_num
    x_lims(i, :) = ax_list(i).XLim;
end
% Find out the x range for all curves
x_data_ranges = fliplr(x_lims);
for i = 1:ax_num
    ax = ax_list(i);
    lines = ax.Children;
    for j = 1:length(lines)
        if isa(lines(j), 'matlab.graphics.chart.primitive.Line')
            x_data = lines(j).XData;
            x_data = x_data(~isnan(lines(j).YData));
            x_data_ranges(2 * i - 1) = min(x_data_ranges(2 * i - 1), min(x_data));
            x_data_ranges(2 * i) = max(x_data_ranges(2 * i), max(x_data));
        end
    end
end

% Verify zoom order: zoom in or zoom out.
if diff(x_lims(1,:)) > diff(x_lims(2,:))
    zoom_in = true;
else
    zoom_in = false;
end

% Add highlited box and connection lines to indicate the zoom range
box_style = {'FaceColor', [0.8, 0.5, 0.5], 'EdgeColor', 'none', 'FaceAlpha', 0.2};
conn_line_style = {'color', 'k', 'linewidth', 1.2, 'linestyle', '--'};
fig = ax_list(1).Parent;
for i = 1:ax_num-1
    if zoom_in
        ax_wider = ax_list(i);
        ax_narrow = ax_list(i+1);
        x_lim_narrow = x_lims(i+1,:);

        [xw, yw] = convert_coord_ax_to_fig(ax_wider, ax_narrow.XLim, ax_wider.YLim([1,1]));
        [xn, yn] = convert_coord_ax_to_fig(ax_narrow, ax_narrow.XLim, ax_narrow.YLim([2,2]));
    else
        ax_wider = ax_list(i+1);
        ax_narrow = ax_list(i);
        x_lim_narrow = x_lims(i,:);

        [xw, yw] = convert_coord_ax_to_fig(ax_wider, ax_narrow.XLim, ax_wider.YLim([2,2]));
        [xn, yn] = convert_coord_ax_to_fig(ax_narrow, ax_narrow.XLim, ax_narrow.YLim([1,1]));
    end
    % Add a box to indicate the zoom range in the wider axis. i.e. highlight x_lim_narrow in ax_wider.
    % Here we use patch to draw the box, becuase it uses the axis unit.
    % patch(ax_wider, x_lim_narrow([1,2,2,1]), ax_wider.YLim([1,1,2,2]), ...
    %     [0.8, 0.1, 0.1], 'EdgeColor', 'none', 'FaceAlpha', 0.2);
    patch(ax_wider, 'XData', x_lim_narrow([1,2,2,1]), 'YData', ax_wider.YLim([1,1,2,2]), box_style{:});

    % Add connection lines to indicate the zoom range in the narrow axis.
    annotation(fig, 'line', [xw(1), xn(1)], [yw(1), yn(1)], conn_line_style{:});
    annotation(fig, 'line', [xw(2), xn(2)], [yw(2), yn(2)], conn_line_style{:});
end
end