classdef Config
properties (Constant)
    % Constants
    COLOR_PALETTE = [0, 0.447, 0.741
        0.85, 0.325, 0.098
        0.929, 0.694, 0.125
        0.494, 0.184, 0.556
        0.466, 0.674, 0.188
        0.301, 0.745, 0.933
        0.635, 0.078, 0.184];

    FIG_WIDTH = 900;
    FIG_HEIGHT = 450;
    SUB_FIGURE_HEIGHT = 300;

    FIG_SIZE = Config.get_figure_size(1);

    AX_FONTSIZE = 13;
    AX_LBL_FONTSIZE = 16;
    AX_LGD_FONTSIZE = 12;
    AX_BASE_STYLE = {'Fontsize', Config.AX_FONTSIZE, 'XGrid', 'on', 'YGrid', 'on', 'Box', 'on', ...
        'GridColor', [0.2, 0.2, 0.2], 'GridAlpha', 0.15, 'GridLineWidth', 1.0, ...
        'MinorGridColor', [0.4, 0.4, 0.4], 'MinorGridAlpha', 0.4, 'MinorGridLineWidth', 1.2};

    REGULAR_LINE_STYLE = {'LineStyle', '-', 'Color', Config.COLOR_PALETTE(1, :), 'LineWidth', 2.0};
    REGULAR_MARKER_LINE_STYLE = {'LineStyle', '-', 'Color', Config.COLOR_PALETTE(1, :), 'Marker', 'o', 'LineWidth', 2.0};
    REGULAR_MARKER_STYLE = {'LineStyle', 'none', 'Color', Config.COLOR_PALETTE(1, :), 'Marker', 'o', 'LineWidth', 2.0};
    HIGHLIGHT_MARKER_STYLE = {'LineStyle', 'none', 'Color', [Config.COLOR_PALETTE(2, :), 0.5], 'LineWidth', 2.0, ...
        'Marker', 'hexagram', 'MarkerSize', 10, 'MarkerFaceColor', Config.COLOR_PALETTE(2, :), 'MarkerEdgeColor', 'none'};
end

methods (Static, Access = public)
    function s = get_figure_size(n)
        if n > 1
            s = [Config.FIG_WIDTH, Config.SUB_FIGURE_HEIGHT * n];
        else
            s = [Config.FIG_WIDTH, Config.FIG_HEIGHT];
        end
    end
end
end