function [xm, ym] = fit_peak(x, y)
x0 = mean(x);
y0 = mean(y);
x = x - x0;
y = y - y0;

pf_res = polyfit(x, y, 2);
xm = -pf_res(2) / 2 / pf_res(1);
ym = pf_res * [xm^2; xm; 1];
xm = xm + x0;
ym = ym + y0;
end