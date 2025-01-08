function [fft_spectrum_power, fft_periods] = compute_fft_spectrum(t, y, varargin)
% INPUTS
%   t:      time data
%   y:      signal data
% OPTIONALS
%   'PeriodLim':            period limit for FFT analysis. Default is [].
%   'Window':               window function. Default is 'none'. it can be 'none', 'hann', 'hamming', 'blackman', 'bartlett'.
%   'InterpMethod':         interpolation method. Default is 'spline'. if input t is not evenly spaced, it will be interpolated.
%   'InterpSampleFactor':   sample factor for interpolation. Default is 1.5.
%   'ZeroPaddingFactor':    zero padding factor for FFT. Default is 1. If it is larger than 1, zero padding will be applied.
%   'ZeroPaddingToPower2':  zero padding to the next power of 2. Default is false.

% Parse optional arguments
p = inputParser;
addParameter(p, 'PeriodLim', [], @isnumeric);
addParameter(p, 'Window', 'none', @ischar);
addParameter(p, 'InterpMethod', 'spline', @ischar);
addParameter(p, 'InterpSampleFactor', 1.5, @isnumeric);
addParameter(p, 'ZeroPaddingFactor', 1, @isnumeric);
addParameter(p, 'ZeroPaddingToPower2', false, @islogical);
parse(p, varargin{:});

% Check whether t is evenly spaced. if not, interpolate it.
dt = diff(t);
if all(abs(dt - dt(1)) < 1e-6)
    x = t;
else
    interp_num = round((max(t) - min(t)) / mean(dt) * p.Results.InterpSampleFactor);
    interp_x = linspace(min(t), max(t), interp_num + 1);
    interp_y = interp1(t, y, interp_x, p.Results.InterpMethod);
    x = interp_x;
    y = interp_y;
end

% Zero mean
y_zm = y(:) - mean(y);

% Window function
if ~strcmp(p.Results.Window, 'none')
    window_func = str2func(p.Results.Window);
    y_zm = y_zm .* window_func(length(y_zm));
end

period_factor = 1;
if p.Results.ZeroPaddingFactor > 1
    y_len = length(y_zm);
    if p.Results.ZeroPaddingToPower2
        y_zm = [y_zm; zeros(2^nextpow2(y_len * p.Results.ZeroPaddingFactor) - y_len, 1)];
    else
        y_zm = [y_zm; zeros(p.Results.ZeroPaddingFactor * y_len - length(y_zm), 1)];
    end
    period_factor = (length(y_zm) - 1) / (y_len - 1);
end


y_fft = fft(y_zm);
y_fft = y_fft(1:floor(length(y_fft)/2));
fft_periods = (max(x) - min(x)) * period_factor ./ ((1:length(y_fft))' - 1);
fft_spectrum_power = abs(y_fft);

if ~isempty(p.Results.PeriodLim)
    plot_mask = fft_periods >= p.Results.PeriodLim(1) & fft_periods <= p.Results.PeriodLim(2);
    fft_periods = fft_periods(plot_mask);
    fft_spectrum_power = fft_spectrum_power(plot_mask);
end
end