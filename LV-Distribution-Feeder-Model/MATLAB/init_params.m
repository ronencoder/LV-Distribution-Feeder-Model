
%% init_params.m - Circuit and feeder parameters

% System
f = 50;
Vll = 400;
Vph = Vll/sqrt(3);

% 11 kV source
Ssc = 100e6;
XR = 5;
Zs = (11e3)^2/Ssc;
Xs = Zs*XR/sqrt(1+XR^2);
Rs = Xs/XR;
Ls = Xs/(2*pi*f);

% Transformer: 50 kVA, 11/0.4 kV
Sn = 50e3;
Z_pu = 0.04;
Pcu = 1.1e3;
Pfe = 0.19e3;

R_pu = Pcu/Sn;
X_pu = sqrt(Z_pu^2 - R_pu^2);

R1 = R_pu/2;
R2 = R_pu/2;
L1 = X_pu/2;
L2 = X_pu/2;

Rm = Sn/Pfe;
Lm = 100;

I_rated = Sn/(sqrt(3)*Vll);

% LV feeder
n_pole = 10;
span = 0.040;             % km

R_ph = 0.443;             % ohm/km
X_ph = 0.090;             % ohm/km
R_n = 0.600;              % ohm/km
X_n = 0.100;              % ohm/km

% Household load scaling
load_level = 1.0;



%% Derived LV feeder line parameters (per span)

Rl_ph = R_ph * span;
Ll_ph = (X_ph * span) / (2*pi*f);

Rl_n = R_n * span;
Ll_n = (X_n * span) / (2*pi*f);
