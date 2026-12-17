%%
%             Agent Logic
%       Lateral Optimal Control Solution
%                2025
%
%%
clear; clc; close all

%% Define a symbolic variables use "syms" (e.g. syms s(t)) and the cost function.
% Symbolic variables
syms n(t) b(t) c(t) r(t) l1(t) l2(t) l3(t);
syms V T n0 b0 c0 nf

%% Define the system model by mean the relation between the variables. 
% Plant equations
ode1 = diff(n) == V*b;
ode2 = diff(b) == V*c;
ode3 = diff(c) == r;

%% Define the Lagrangian and the Hamiltonian.
% Lagrangian
L = r^2;

% Hamiltonian
H = L + l1*rhs(ode1)+l2*rhs(ode2)+l3*rhs(ode3);

%% Solve the optimal control problem (Solving the Hamiltonian). 
% Derivative of Hamiltonian w.r.t. the control
dr = functionalDerivative(H, r);
syms opt_r;
% Optimal solution
opt_r = solve(dr==0, r(t));

%% Write the second optimality condition.
% Second Optimality Condition
Dl1 = diff(l1, t) + functionalDerivative(H, n) == 0;
Dl2 = diff(l2, t) + functionalDerivative(H, b) == 0;
Dl3 = diff(l3, t) + functionalDerivative(H, c) == 0;

%% Substitute the optimal solution opt_u to state equations
% New system equation
ode3s = subs(ode3, r, opt_r);

%% Define the Boundary condition on initial state and Boundary condition on final state
% Boundary condition on initial and final states  
ICs = ['n(0)=n0'; 'b(0)=b0'; 'c(0)=c0'];
FCs = ['n(T)=nf'; 'b(T)=0 '; 'l3(T)=0'];

%% Find the solution of the OCP imposing the boundary condition
% Solution of the optimal control problem
sol_opt = dsolve([ode1, ode2, ode3s, Dl1, Dl2, Dl3], [str2sym(ICs); str2sym(FCs)]);

disp('Optimal polynomial lateral displacement:');
pretty(sol_opt.n)

disp('Optimal polynomial heading relative to the lane:');
pretty(sol_opt.b)

disp('Optimal polynomial curvature relative to the lane:');
pretty(sol_opt.c)

%% Get the optimal control solution
% Obtain optimal control solution
sol_opt.r = subs(opt_r, l3, sol_opt.l3);

%% Export the solution in a matlab function
% Create the matlab function for the solutions
n_opt_fun = matlabFunction(sol_opt.n,'Vars',[t,V,T,n0,b0,c0,nf],'File','n_opt.m');
b_opt_fun = matlabFunction(sol_opt.b,'Vars',[t,V,T,n0,b0,c0,nf],'File','b_opt.m');
c_opt_fun = matlabFunction(sol_opt.c,'Vars',[t,V,T,n0,b0,c0,nf],'File','c_opt.m');
r_opt_fun = matlabFunction(sol_opt.r,'Vars',[t,V,T,n0,b0,c0,nf],'File','r_opt.m');

%% Create the matlab function for the solution using the coeffs
q = sym('q',[1 6]);
coeffs_n_opt = q(1) + q(2)*t + q(3)*(t^2)/2 + q(4)*(t^3)/6 + q(5)*(t^4)/24 + q(6)*(t^5)/120;
coeffs_b_opt = diff(coeffs_n_opt, t) / V;
coeffs_c_opt = diff(coeffs_b_opt, t) / V;
coeffs_r_opt = diff(coeffs_c_opt, t);
coeffs_n_opt_fun = matlabFunction(coeffs_n_opt, 'Vars', {t, q, V}, 'File', 'coeffs_n_opt.m');
coeffs_b_opt_fun = matlabFunction(coeffs_b_opt, 'Vars', {t, q, V}, 'File', 'coeffs_b_opt.m');
coeffs_c_opt_fun = matlabFunction(coeffs_c_opt, 'Vars', {t, q, V}, 'File', 'coeffs_c_opt.m');
coeffs_r_opt_fun = matlabFunction(coeffs_r_opt, 'Vars', {t, q, V}, 'File', 'coeffs_r_opt.m');

%% Export the coefficent list in a matlab function
% Scale polynomial coefficients to the Taylor coefficient convention.
lat_coef_list_var = coeffs(sol_opt.n,t) .* [1,1,2,6,24,120];
lat_coef_list_fun = matlabFunction(lat_coef_list_var, 'Vars', [V,T,n0,b0,c0,nf], 'File', 'lat_coef_list.m');

n_from_coeffs = subs(coeffs_n_opt, q, lat_coef_list_var);
coefficient_error = simplify(sol_opt.n - n_from_coeffs);
if ~isAlways(coefficient_error == 0)
    error('The lateral coefficient vector does not reconstruct n(t).');
end

%% Export the lateral total cost in a matlab function
lat_total_cost_var = simplify(int(sol_opt.r^2,t,0,T));
lat_total_cost_fun = matlabFunction(lat_total_cost_var, 'Vars', [V,T,n0,b0,c0,nf], 'File', 'lat_total_cost.m');

%% Inspect solutions
Tval = 4.0;
Vval = 10.0;
n0val = 0.0;
b0val = 0.0;
c0val = 0.0;
nfval = 1.0;

t_list = linspace(0,Tval,100);
x_list = Vval*t_list;

% Evaluate the symbolic OCP solution.
n_list = n_opt_fun(t_list,Vval,Tval,n0val,b0val,c0val,nfval);
b_list = b_opt_fun(t_list,Vval,Tval,n0val,b0val,c0val,nfval);
c_list = c_opt_fun(t_list,Vval,Tval,n0val,b0val,c0val,nfval);
r_list = r_opt_fun(t_list,Vval,Tval,n0val,b0val,c0val,nfval);

% Evaluate the same trajectories from the polynomial coefficient list.
q_list = lat_coef_list_fun(Vval,Tval,n0val,b0val,c0val,nfval);
n_coeff_list = coeffs_n_opt_fun(t_list,q_list,Vval);
b_coeff_list = coeffs_b_opt_fun(t_list,q_list,Vval);
c_coeff_list = coeffs_c_opt_fun(t_list,q_list,Vval);
r_coeff_list = coeffs_r_opt_fun(t_list,q_list,Vval);

figure(1)
subplot(2,4,1)
plot(t_list,n_list,'b'); hold on
plot(t_list,n_coeff_list,'r--');
grid on
xlabel('Time (s)','Interpreter','latex');
ylabel('Lateral displacement $n$ (m)','Interpreter','latex');
legend('OCP solution','From coefficients','Location','best');

subplot(2,4,2)
plot(t_list,b_list,'b'); hold on
plot(t_list,b_coeff_list,'r--');
grid on
xlabel('Time (s)','Interpreter','latex');
ylabel('Heading $b$ (rad)','Interpreter','latex');
legend('OCP solution','From coefficients','Location','best');

subplot(2,4,3)
plot(t_list,c_list,'b'); hold on
plot(t_list,c_coeff_list,'r--');
grid on
xlabel('Time (s)','Interpreter','latex');
ylabel('Relative curvature $c$ (rad/m)','Interpreter','latex');
legend('OCP solution','From coefficients','Location','best');

subplot(2,4,4)
plot(t_list,r_list,'b'); hold on
plot(t_list,r_coeff_list,'r--');
grid on
xlabel('Time (s)','Interpreter','latex');
ylabel('Curvature rate $r$ (rad/(m s))','Interpreter','latex');
legend('OCP solution','From coefficients','Location','best');

subplot(2,4,5)
plot(x_list,n_list,'b'); hold on
plot(x_list,n_coeff_list,'r--');
grid on
xlabel('Longitudinal distance $x$ (m)','Interpreter','latex');
ylabel('Lateral displacement $n$ (m)','Interpreter','latex');
legend('OCP solution','From coefficients','Location','best');

subplot(2,4,6)
plot(x_list,b_list,'b'); hold on
plot(x_list,b_coeff_list,'r--');
grid on
xlabel('Longitudinal distance $x$ (m)','Interpreter','latex');
ylabel('Heading $b$ (rad)','Interpreter','latex');
legend('OCP solution','From coefficients','Location','best');

subplot(2,4,7)
plot(x_list,c_list,'b'); hold on
plot(x_list,c_coeff_list,'r--');
grid on
xlabel('Longitudinal distance $x$ (m)','Interpreter','latex');
ylabel('Relative curvature $c$ (rad/m)','Interpreter','latex');
legend('OCP solution','From coefficients','Location','best');

subplot(2,4,8)
plot(x_list,r_list,'b'); hold on
plot(x_list,r_coeff_list,'r--');
grid on
xlabel('Longitudinal distance $x$ (m)','Interpreter','latex');
ylabel('Curvature rate $r$ (rad/(m s))','Interpreter','latex');
legend('OCP solution','From coefficients','Location','best');