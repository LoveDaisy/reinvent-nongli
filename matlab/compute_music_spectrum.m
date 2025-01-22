function [music_spectrum_power, music_periods] = compute_music_spectrum(t, y, probe_period, varargin)
% INPUTS
%   t:      time data
%   y:      signal data
% OPTIONALS
%   'InterpMethod':         interpolation method. Default is 'spline'. if input t is not evenly spaced, it will be interpolated.
%   'InterpSampleFactor':   sample factor for interpolation. Default is 1.5.
%   'NoiseSubspace':        number of noise subspace. Default is 3. When <= 0, it will be chosen automatically.
%   'ScaleFactor':          scale factor for plot. Default is 1.

% Parse optional arguments
p = inputParser;
addParameter(p, 'InterpMethod', 'spline', @ischar);
addParameter(p, 'InterpSampleFactor', 1.5, @isnumeric);
addParameter(p, 'NoiseSubspace', 3, @isnumeric);
addParameter(p, 'ScaleFactor', 1, @isnumeric);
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
dx = mean(diff(x));

% Zero mean
y_zm = y(:) - mean(y);

sample_freq = 1/dx;
sample_len = length(y_zm);
piece_intv = 1;
piece_len = min(floor(sample_len / 2), 1500);
piece_num = floor((sample_len - piece_len + 1) / piece_intv);      % Slice signal into pieces
data_pieces = zeros(piece_len, piece_num);
for i = 1:piece_num
    data_pieces(:, i) = y_zm((i-1)*piece_intv+(1:piece_len))';
end

Rx = data_pieces * data_pieces' / piece_num;    % Estimate signal correlation matrix
[u, s, ~] = svd(Rx);    % SVD decomposition to find noise subspace
s = diag(s);            % Singular values

noise_subspace = p.Results.NoiseSubspace;
if noise_subspace == 0
    % Choose the minimum number of noise subspace that explains 0.5% of the total energy.
    signal_subspace = find(cumsum(s) / sum(s) > 0.995, 1);
    noise_subspace = length(s) - signal_subspace;
elseif noise_subspace < 0
    noise_subspace = length(s) + noise_subspace;
end
music_periods = unique(probe_period(:));
p_f = 1./music_periods;

% Construct probe signal basis
p_sig_basis = cat(3, sin(p_f * (0:1/sample_freq:(piece_len-1)/sample_freq) * 2 * pi), ...
    cos(p_f * (0:1/sample_freq:(piece_len-1)/sample_freq) * 2 * pi));

% Detect MUSIC component
p_mu = sum((p_sig_basis(:, :, 1) * u(:, end-noise_subspace+1:end)).^2, 2) + ...
    sum((p_sig_basis(:, :, 2) * u(:, end-noise_subspace+1:end)).^2, 2);
music_spectrum_power = 1 ./ (p_mu + 1e-8);
music_spectrum_power = music_spectrum_power * p.Results.ScaleFactor;
end