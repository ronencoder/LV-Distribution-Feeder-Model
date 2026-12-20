%% households.m
% Read household input data from household_data.xlsx.
% Run init_params.m BEFORE this script.
% Choose: scenario_case = "unbalanced" or "balanced";

if ~exist('scenario_case','var')
    scenario_case = "unbalanced";
end

data_file = fullfile(pwd,'household_data.xlsx');
assert(isfile(data_file), 'household_data.xlsx was not found in the current project folder.');

T = readtable(data_file,'Sheet','Households','VariableNamingRule','preserve');

% Basic validation
required = {'Household','MCB_A','P_W','Q_var','AppP_W','AppQ_var', ...
            'Phase_Unbalanced','Phase_Balanced','AppOn'};
assert(all(ismember(required,T.Properties.VariableNames)), ...
    'Excel column headings do not match the required headings.');
assert(height(T)==30, 'Expected exactly 30 household rows.');
assert(all(T.MCB_A>0) && all(T.P_W>=0) && all(T.Q_var>=0) && ...
       all(T.AppP_W>=0) && all(T.AppQ_var>=0), ...
       'MCB and power values must be non-negative, with MCB greater than zero.');
assert(all(ismember(T.Phase_Unbalanced,[1 2 3])) && ...
       all(ismember(T.Phase_Balanced,[1 2 3])), ...
       'Phase values must be 1, 2, or 3.');
assert(all(ismember(T.AppOn,[0 1])), 'AppOn must be 0 or 1.');

switch lower(string(scenario_case))
    case "unbalanced"
        T.Phase = T.Phase_Unbalanced;
    case "balanced"
        T.Phase = T.Phase_Balanced;
    otherwise
        error('scenario_case must be "unbalanced" or "balanced".');
end

n_pole = 10;
N_hh = height(T);
pf_base = 0.9; %#ok<NASGU>

% Same variable names used by the existing Simulink model
hh_P = T.P_W';
hh_Q = T.Q_var';
ap_P = T.AppP_W';
ap_Q = T.AppQ_var';
app_manual = T.AppOn';

% Existing model load blocks use hh_P(k) and hh_Q(k).
% Appliance arrays are retained for future appliance switching.
% Total base-load check against MCB rating
Vn = Vph;
S_base = hypot(T.P_W,T.Q_var);
S_appliance = hypot(T.AppP_W,T.AppQ_var);
assert(all(S_base + S_appliance <= 0.8*T.MCB_A*Vn), ...
    'At least one household exceeds 80%% of its MCB apparent-power capacity.');

disp("Loaded household data from Excel.");
disp("Selected scenario: " + string(scenario_case));
disp(table(T.Household,T.MCB_A,T.P_W,T.Q_var,T.Phase, ...
    'VariableNames',{'Household','MCB_A','P_W','Q_var','Phase'}));

phase_counts = accumarray(T.Phase,1,[3 1]);
disp(table((1:3)',phase_counts,'VariableNames',{'Phase','Households'}));
