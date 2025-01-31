function h_line = plot_with_star_map(ax, data_RA, data_Dec, varargin)
% INPUTS
%   ax:               axis handle
%   data_RA:          right ascension in degree
%   data_Dec:         declination in degree
% OPTIONALS
%   'RARangeShift':   right ascension shift in degree. Default is 0.
%   'Join':           {true}, logical, whether to join the points.

RA_set = cell(1 + length(varargin)/2, 1);
Dec_set = cell(1 + length(varargin)/2, 1);
RA_set{1} = data_RA;
Dec_set{1} = data_Dec;
data_cnt = 1;
for i = 1:2:length(varargin)
    if ~isnumeric(varargin{i})
        varargin = varargin(i:end);
        break;
    end
    data_cnt = data_cnt + 1;
    RA_set{data_cnt} = varargin{i};
    Dec_set{data_cnt} = varargin{i+1};
end

% Parse optional arguments
p = inputParser;
addParameter(p, 'RARangeShift', 0);
addParameter(p, 'Join', true);
parse(p, varargin{:});

next_plot = ax.NextPlot;
ax.NextPlot = 'add';

plot_star_map_background(ax, p.Results.RARangeShift);
h_line = cell(1, data_cnt);
for i = 1:data_cnt
    join = p.Results.Join(min(i, length(p.Results.Join)));
    h_line{i} = plot_star_map_data(ax, RA_set{i}, Dec_set{i}, p.Results.RARangeShift, join);
end

ax.NextPlot = next_plot;
end

function h_line = plot_star_map_data(ax, data_RA, data_Dec, RA_range_shift, join)
data_RA = mod(data_RA - RA_range_shift, 360) + RA_range_shift;
tmp_diff = diff(data_RA);
brk_cnt = sum(abs(tmp_diff) > 180);
if brk_cnt > 0 && join
    new_data_RA = zeros(1, length(data_RA) + 3*brk_cnt);
    new_data_Dec = zeros(1, length(data_Dec) + 3*brk_cnt);
    tmp_offset = 0;
    for i = 1:length(data_RA)-1
        if tmp_diff(i) > 180
            new_data_RA(i + tmp_offset) = data_RA(i);
            new_data_Dec(i + tmp_offset) = data_Dec(i);
            new_data_RA(i + tmp_offset + 1) = data_RA(i + 1) - 360;
            new_data_Dec(i + tmp_offset + 1) = data_Dec(i + 1);
            new_data_RA(i + tmp_offset + 2) = nan;
            new_data_Dec(i + tmp_offset + 2) = nan;
            new_data_RA(i + tmp_offset + 3) = data_RA(i) + 360;
            new_data_Dec(i + tmp_offset + 3) = data_Dec(i);
            tmp_offset = tmp_offset + 3;
        elseif tmp_diff(i) < -180
            new_data_RA(i + tmp_offset) = data_RA(i);
            new_data_Dec(i + tmp_offset) = data_Dec(i);
            new_data_RA(i + tmp_offset + 1) = data_RA(i + 1) + 360;
            new_data_Dec(i + tmp_offset + 1) = data_Dec(i + 1);
            new_data_RA(i + tmp_offset + 2) = nan;
            new_data_Dec(i + tmp_offset + 2) = nan;
            new_data_RA(i + tmp_offset + 3) = data_RA(i) - 360;
            new_data_Dec(i + tmp_offset + 3) = data_Dec(i);
            tmp_offset = tmp_offset + 3;
        else
            new_data_RA(i + tmp_offset) = data_RA(i);
            new_data_Dec(i + tmp_offset) = data_Dec(i);
        end
    end
    new_data_RA(end) = data_RA(end);
    new_data_Dec(end) = data_Dec(end);
    data_RA = new_data_RA;
    data_Dec = new_data_Dec;
end
if join
    h_line = plot(ax, data_RA, data_Dec, '-');
else
    h_line = plot(ax, data_RA, data_Dec, 'o');
end
end

function plot_star_map_background(ax, RA_range_shift)
% Read data
fprintf('Reading star data...');
star_data = readtable('../data/stars.csv');
constellation_data = readtable('../data/constellations.csv');
fprintf('done\n');

data_RA = mod(star_data.RA - RA_range_shift, 360) + RA_range_shift;
data_Dec = star_data.DEC;
% data_RA(data_RA > 180) = data_RA(data_RA > 180) - 360;

BACKGROUND_COLOR = [1, 1, 1] * 1.0;
STAR_COLOR = [1, 1, 1] * 0.15;
AX_FRAME_COLOR = [1, 1, 1] * 0.15;
CONSTELLATION_LINE_COLOR = [0.1, 0.3, 0.5, 0.5];

% Plot constellation lines
[cst_names, ~, cst_idx] = unique(constellation_data.CONSTELLATION);
for i = 1:length(cst_names)
    star_idx = constellation_data{cst_idx == i, {'STAR1', 'STAR2'}}';
    star_idx = star_idx(:, all(~isnan(star_idx)));
    tmp_shp = size(star_idx);
    tmp_idx = star_data.HIP == star_idx(:)';
    star_idx = zeros(1, size(tmp_idx, 2));
    for j = 1:size(tmp_idx, 2)
        ii = find(tmp_idx(:, j));
        if isempty(ii)
            star_idx(j) = nan;
        else
            star_idx(j) = ii;
        end
    end
    star_idx = reshape(star_idx, tmp_shp);
    star_idx = star_idx(:, ~any(isnan(star_idx)));
    tmp_x = data_RA(star_idx);
    tmp_y = data_Dec(star_idx);
    line_cnt = size(tmp_x, 2);

    % Handle angle wrapping
    tmp_diff = diff(tmp_x);
    brk_cnt = sum(abs(tmp_diff) > 180);
    if brk_cnt > 0
        new_tmp_x = zeros(2, line_cnt + brk_cnt);
        new_tmp_y = zeros(2, line_cnt + brk_cnt);
        tmp_offset = 0;
        for j = 1:line_cnt
            if tmp_diff(j) > 180
                new_tmp_x(:, j + tmp_offset) = [tmp_x(1, j) + 360; tmp_x(2, j)];
                new_tmp_y(:, j + tmp_offset) = tmp_y(:, j);
                new_tmp_x(:, j + tmp_offset + 1) = [tmp_x(1, j); tmp_x(2, j) - 360];
                new_tmp_y(:, j + tmp_offset + 1) = tmp_y(:, j);
                tmp_offset = tmp_offset + 1;
            elseif tmp_diff(j) < -180
                new_tmp_x(:, j + tmp_offset) = [tmp_x(1, j) - 360; tmp_x(2, j)];
                new_tmp_y(:, j + tmp_offset) = tmp_y(:, j);
                new_tmp_x(:, j + tmp_offset + 1) = [tmp_x(1, j); tmp_x(2, j) + 360];
                new_tmp_y(:, j + tmp_offset + 1) = tmp_y(:, j);
                tmp_offset = tmp_offset + 1;
            else
                new_tmp_x(:, j + tmp_offset) = tmp_x(:, j);
                new_tmp_y(:, j + tmp_offset) = tmp_y(:, j);
            end
        end
        line_cnt = line_cnt + brk_cnt;
        tmp_x = new_tmp_x;
        tmp_y = new_tmp_y;
    end
    tmp_sep = nan(1, line_cnt);
    plot(ax, reshape([tmp_x; tmp_sep], [], 1), reshape([tmp_y; tmp_sep], [], 1), ...
        'Color', CONSTELLATION_LINE_COLOR, 'LineWidth', 0.5);
end

% Plot stars
tmp_idx = star_data.MAG < 4.5;
s = exp(-star_data.MAG(tmp_idx)*0.30+3.7);
scatter(ax, data_RA(tmp_idx), data_Dec(tmp_idx), s, STAR_COLOR, 'filled', ...
    'MarkerEdgeColor', BACKGROUND_COLOR, 'LineWidth', 1.5);

set(ax, Config.AX_BASE_STYLE{:});
box(ax, 'on');
ax.DataAspectRatio = [1,1,1];
ax.Color = BACKGROUND_COLOR;
ax.XColor = AX_FRAME_COLOR;
ax.YColor = AX_FRAME_COLOR;
ax.GridLineStyle = '--';
ax.GridLineWidth = 0.8;

ax.XTick = RA_range_shift:60:(360+RA_range_shift);
ax.YTick = -90:30:90;
ax.XLim = [RA_range_shift, 360+RA_range_shift]+[-1,1]*3;
ax.YLim = [-90, 90]+[-1,1]*3;

xlabel(ax, 'RA (degree)', 'FontSize', Config.AX_LBL_FONTSIZE);
ylabel(ax, 'Dec (degree)', 'FontSize', Config.AX_LBL_FONTSIZE);
end