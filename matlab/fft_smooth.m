function val_smooth = fft_smooth(t, val, varargin)
% INPUTS
%   t:          datetime array. It should be evenly spaced.
%   val:        value array. It should be evenly spaced.
% OPTIONALS:
%   'PowerTh':           {0}, scalar, power threshold. Components with power less than this value will be set to zero.
%   'PeriodRanges':      {[]}, n*2 array, period ranges. Components with periods in these ranges will be set to zero.

% Parse optional arguments
p = inputParser;
addParameter(p, 'PowerTh', 0, @isnumeric);
addParameter(p, 'PeriodRanges', [], @(x)size(x,2)==2);
parse(p, varargin{:});

% Check whether the input t is evenly spaced
dt0 = t(2) - t(1);
if ~all(diff(t) == dt0)
    error('The input datetime array is not evenly spaced.');
end

% Compute the FFT
row_vec = size(val, 1) == 1;
val = val(:);
% Remove the linear trend
y_lin = polyval(polyfit(1:length(val), val, 1), (1:length(val))');
val = val - y_lin;
val = [wrev(val); val; wrev(val)];      % Mirror the FFT to avoid the edge effect
tmp_fft = fft(val);

% Take the first half of the FFT
tmp_fft = tmp_fft(1:ceil((length(tmp_fft)-1)/2)+1);
tmp_fft_period = (max(t) - min(t)) ./ ((1:length(tmp_fft))' - 1) * 3;

% Remove components with power less than the threshold
peak_power = max(abs(tmp_fft));
tmp_fft(abs(tmp_fft) < p.Results.PowerTh*peak_power) = 0;
% Remove components with periods in the specified ranges
if ~isempty(p.Results.PeriodRanges)
    for i = 1:size(p.Results.PeriodRanges, 1)
        tmp_fft(tmp_fft_period >= p.Results.PeriodRanges(i, 1) & tmp_fft_period <= p.Results.PeriodRanges(i, 2)) = 0;
    end
end

% Reconstruct the signal
val_len = length(val);
if mod(val_len, 2) == 0
    val_smooth = real(ifft([tmp_fft; conj(wrev(tmp_fft(2:end-1)))]));
else
    val_smooth = real(ifft([tmp_fft; conj(wrev(tmp_fft(2:end)))]));
end
val_len = length(val)/3;
val_smooth = val_smooth((1:val_len)+val_len);
val_smooth = val_smooth + y_lin;
if row_vec
    val_smooth = val_smooth';
end
end