function xyz = convert_sph_to_xyz(lon_lat, varargin)
% INPUTS:
%   lon_lat:    Nx2 matrix, spherical coordinates. In degrees.
% OPTIONALS:
%   'SphAxes':  3*3 matrix, axes of the input sphere. Each column is a basis vector. Default: eye(3)

% Parse optional arguments
p = inputParser;
addParameter(p, 'SphAxes', eye(3), @isnumeric);
parse(p, varargin{:});

% Convert to Cartesian coordinates
[x, y, z] = sph2cart(deg2rad(lon_lat(:,1)), deg2rad(lon_lat(:,2)), 1);
xyz = [x, y, z] * p.Results.SphAxes';
end