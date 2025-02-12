function lon_lat = convert_xyz_to_sph(xyz, varargin)
% INPUTS:
%   xyz:        Nx3 matrix, Cartesian coordinates
% OPTIONALS:
%   'SphAxes':  3*3 matrix, new axes of the output sphere. Each column is a basis vector. Default: eye(3)
%   'Unwrap':   logical, whether to unwrap the longitude. Default: false

% Parse optional arguments
p = inputParser;
addParameter(p, 'SphAxes', eye(3), @isnumeric);
addParameter(p, 'Unwrap', false, @islogical);
parse(p, varargin{:});

% Convert to output axes
xyz = xyz * p.Results.SphAxes;
% Convert to spherical coordinates
[lon, lat, ~] = cart2sph(xyz(:,1), xyz(:,2), xyz(:,3));
if p.Results.Unwrap
    lon = unwrap(lon);
end
lon = rad2deg(lon);
lat = rad2deg(lat);
lon_lat = [lon, lat];
end