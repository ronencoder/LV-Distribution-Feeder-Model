%% Unbalanced
clear;
clc;

init_params;

scenario_case = "unbalanced";
households;

open_system('lv_feeder_unbalanced');

%% after running simulation
calc_VIPQ;
household_results;

%% Balanced
clear;
clc;

init_params;

scenario_case = "balanced";
households;

open_system('lv_feeder_balanced');

%% after running simulation
calc_VIPQ;
household_results;