function basis = fit_great_circle(lon, lat)
% Find the pricipal pole.
[x, y, z] = sph2cart(deg2rad(lon), deg2rad(lat), 1);
xyz = [x, y, z];
M = xyz' * xyz;
[u, ~, ~] = svd(M);
z0 = u(:, 3);

% Find the new Baidao axes frame.
x0 = cross(z0, [0;0;1]);
x0 = x0 / norm(x0);
if x0(1) < 0
    x0 = -x0;
end
y0 = cross(z0, x0);
basis = [x0, y0, z0];
end