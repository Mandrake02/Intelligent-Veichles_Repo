time = 1.;
const_vel = 30.;
final_time = 10.;
n0val = 0.;
a0val = 0.;
b0val = 0.;
c0val = 0.;
nfval = 2.;

%% Test pass primitive
[n] = n_opt(time, const_vel, final_time, n0val, b0val, c0val, nfval);
[b] = b_opt(time, const_vel, final_time, n0val, b0val, c0val, nfval);
[c] = c_opt(time, const_vel, final_time, n0val, b0val, c0val, nfval);
[r] = r_opt(time, const_vel, final_time, n0val, b0val, c0val, nfval);
[coefs] = lat_coef_list(const_vel, final_time, n0val, b0val, c0val, nfval);
[cost] = lat_total_cost(const_vel, final_time, n0val, b0val, c0val, nfval);