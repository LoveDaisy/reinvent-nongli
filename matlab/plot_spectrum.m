function [T, y, h, varargout] = plot_spectrum(ax, x, y, varargin)
% INPUTS:
%   ax:             axis to plot on
%   x:              x-axis data
%   y:              y-axis data
% OPTIONALS:
%   'Referenct':        reference x-data. Default is NaN.
%   'FitPeak':          fit peak to spectrum. Default is false.
%   'SpectrumFunc':     function to calculate spectrum. Default is @compute_fft_spectrum.
%   'SpectrumArgs':     arguments for spectrum function. Default is {}.

% Parse optional arguments
p = inputParser;
addParameter(p, 'Reference', NaN, @isnumeric);
addParameter(p, 'FitPeak', false, @islogical);
addParameter(p, 'SpectrumFunc', @compute_fft_spectrum, @(x) isa(x, 'function_handle'));
addParameter(p, 'SpectrumArgs', {}, @iscell);
parse(p, varargin{:});

ax_num = length(ax);
h = cell(ax_num, 1);
if nargout > 3
    h_ref = cell(ax_num, 1);
end

[spectrum_power, spectrum_periods] = p.Results.SpectrumFunc(x, y, p.Results.SpectrumArgs{:});
if p.Results.FitPeak
    [~, idx] = max(spectrum_power);
    [T, y] = fit_peak(spectrum_periods(idx-2:idx+2), spectrum_power(idx-2:idx+2));
else
    [y, idx] = max(spectrum_power);
    T = spectrum_periods(idx);
end

ref_line_style = {'k--', 'LineWidth', 1.2};
for i = 1:ax_num
    ax_next = ax(i).NextPlot;
    ax(i).NextPlot = 'add';
    h{i} = plot(ax(i), spectrum_periods, spectrum_power, Config.REGULAR_LINE_STYLE{:});

    if ~isnan(p.Results.Reference)
        h_ref{i} = plot(ax(i), [p.Results.Reference, p.Results.Reference], ax(i).YLim, ref_line_style{:});
    end
    ax(i).NextPlot = ax_next;
end
if ~isnan(p.Results.Reference) && nargout > 3
    varargout{1} = h_ref;
end
end