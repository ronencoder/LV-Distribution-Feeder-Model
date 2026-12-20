
%% household_results.m
% LV Distribution Feeder - Household and Simulated Electrical Results
%
% Run order:
% 1. init_params.m
% 2. Set scenario_case
% 3. households.m
% 4. out = sim('lv_feeder_unbalanced') or balanced model
% 5. household_results.m
%
% Required Simulink outputs:
% out.Iabc, out.Vabc, out.In
%
% Optional:
% out.Pload, out.Qload
% out.Vend_A, out.Vend_B, out.Vend_C

%% 1. Create output directory

out_dir = fullfile(pwd,'results',char(scenario_case));

if ~exist(out_dir,'dir')
    mkdir(out_dir);
end

%% 2. Estimated household RMS current

P_total_hh = T.P_W + T.AppOn.*T.AppP_W;
Q_total_hh = T.Q_var + T.AppOn.*T.AppQ_var;

S_total_hh = hypot(P_total_hh,Q_total_hh);
I_hh = S_total_hh./Vn;

T.P_total_W = P_total_hh;
T.Q_total_var = Q_total_hh;
T.S_total_VA = S_total_hh;
T.I_est_A = I_hh;

%% 3. Phase-wise power and equivalent current

P_phase = accumarray(T.Phase,P_total_hh,[3 1],@sum,0);
Q_phase = accumarray(T.Phase,Q_total_hh,[3 1],@sum,0);

S_phase = hypot(P_phase,Q_phase);
I_phase = S_phase./Vn;

phase_names = ["A";"B";"C"];

%% 4. Three-phase current imbalance analysis (estimated)

I_avg = mean(I_phase);

I_deviation = abs(I_phase-I_avg);
I_max_deviation = max(I_deviation);

if I_avg > 0
    current_imbalance_percent = ...
        (I_max_deviation/I_avg)*100;
else
    current_imbalance_percent = 0;
end

I_signed_deviation = I_phase-I_avg;

%% 5. Phase summary table

phase_summary = table( ...
    phase_names,P_phase,Q_phase,S_phase,I_phase, ...
    I_signed_deviation,I_deviation, ...
    'VariableNames',{ ...
    'Phase','P_W','Q_var','S_VA', ...
    'EquivalentCurrent_A','SignedDeviation_A', ...
    'AbsoluteDeviation_A'});

disp(' ');
disp('========================================');
disp('       HOUSEHOLD CURRENT ESTIMATES');
disp('========================================');

disp(T(:,{'Household','Phase','MCB_A','I_est_A'}));

disp(' ');
disp('========================================');
disp('          PHASE SUMMARY');
disp('========================================');

disp(phase_summary);

%% 6. Export household and phase datasets

writetable(T,fullfile(out_dir,'household_results.csv'));

writetable(phase_summary, ...
    fullfile(out_dir,'phase_summary.csv'));

%% 7. Plot individual household current

fig = figure('Name','Estimated household current');

bar(I_hh);
grid on;

xlabel('Household');
ylabel('Estimated current (A RMS)');

title("Household current estimates - " + string(scenario_case));

xticks(1:30);
xticklabels(compose('HH%d',1:30));
xtickangle(60);

exportgraphics(fig, ...
    fullfile(out_dir,'household_current.png'), ...
    'Resolution',200);

%% 8. Plot phase-wise equivalent current

fig = figure('Name','Phase current comparison');

bar(categorical(phase_names),I_phase);
grid on;

xlabel('Phase');
ylabel('Equivalent phase current (A RMS)');

title("Phase loading comparison - " + string(scenario_case));

exportgraphics(fig, ...
    fullfile(out_dir,'phase_current.png'), ...
    'Resolution',200);

%% 9. Plot phase apparent power

fig = figure('Name','Phase apparent power');

bar(categorical(phase_names),S_phase/1000);
grid on;

xlabel('Phase');
ylabel('Apparent power (kVA)');

title("Phase apparent power - " + string(scenario_case));

exportgraphics(fig, ...
    fullfile(out_dir,'phase_kVA.png'), ...
    'Resolution',200);

%% 10. Plot current deviation from average

fig = figure('Name','Phase current deviation');

bar(categorical(phase_names),I_signed_deviation);
hold on;

yline(0,'k--','Average current reference');

grid on;

xlabel('Phase');
ylabel('Current deviation from average (A)');

title(sprintf('Phase current deviation - Imbalance: %.2f %%', ...
    current_imbalance_percent));

exportgraphics(fig, ...
    fullfile(out_dir,'current_imbalance.png'), ...
    'Resolution',200);

%% 11. Read actual Simulink measurements from out

required_signals = {'Iabc','Vabc','In'};

for k = 1:numel(required_signals)
    assert(has_signal(out,required_signals{k}), ...
        'Missing Simulink output: out.%s',required_signals{k});
end

[Iabc,tI] = get_signal(out,'Iabc');
[Vabc,tV] = get_signal(out,'Vabc');
[In,tIn] = get_signal(out,'In');

Iabc = three_phase_matrix(Iabc);
Vabc = three_phase_matrix(Vabc);

% Use common sample count
n = min([numel(tI),numel(tV),numel(tIn), ...
    size(Iabc,1),size(Vabc,1),numel(In)]);

Iabc = Iabc(1:n,:);
Vabc = Vabc(1:n,:);
In = In(1:n);
t = tI(1:n);

%% 12. Calculate actual simulated electrical indicators

% Set true only if the measurement phasors are confirmed as peak values.
measurement_peak_to_rms = false;

if measurement_peak_to_rms
    Iabc = Iabc/sqrt(2);
    Vabc = Vabc/sqrt(2);
    In = In/sqrt(2);
end

Iabc_mag = abs(Iabc);
Vabc_mag = abs(Vabc);
In_mag = abs(In);

% Average phase current at every simulation sample
I_avg_sim = mean(Iabc_mag,2);

% Signed deviation of each phase from average
I_dev_sim = Iabc_mag-I_avg_sim;

% Simulated current imbalance
UI_sim = zeros(n,1);
valid_I = I_avg_sim>0;

UI_sim(valid_I) = ...
    max(abs(I_dev_sim(valid_I,:)),[],2) ...
    ./I_avg_sim(valid_I)*100;

% Neutral current
neutral_current = In_mag;

% Voltage unbalance factor using symmetrical components
a = exp(1j*2*pi/3);

Va = Vabc(:,1);
Vb = Vabc(:,2);
Vc = Vabc(:,3);

V1 = (Va+a*Vb+a^2*Vc)/3;
V2 = (Va+a^2*Vb+a*Vc)/3;

VUF_sim = zeros(n,1);
valid_V = abs(V1)>0;

VUF_sim(valid_V) = ...
    abs(V2(valid_V))./abs(V1(valid_V))*100;

% Transformer loading
transformer_loading = ...
    max(Iabc_mag,[],2)./I_rated*100;

% Summary values
UI_mean = mean(UI_sim);
UI_max = max(UI_sim);

In_mean = mean(neutral_current);
In_max = max(neutral_current);

VUF_mean = mean(VUF_sim);
VUF_max = max(VUF_sim);

loading_mean = mean(transformer_loading);
loading_max = max(transformer_loading);

%% 13. Read active and reactive power measurements

Pload = [];
Qload = [];

if has_signal(out,'Pload')
    [Pload,~] = get_signal(out,'Pload');
    Pload = Pload(:);
end

if has_signal(out,'Qload')
    [Qload,~] = get_signal(out,'Qload');
    Qload = Qload(:);
end

Pload_mean = NaN;
Qload_mean = NaN;
Sload_mean = NaN;

if ~isempty(Pload) && ~isempty(Qload)

    np = min(numel(Pload),numel(Qload));

    Pload = Pload(1:np);
    Qload = Qload(1:np);

    Sload = hypot(Pload,Qload);

    Pload_mean = mean(Pload);
    Qload_mean = mean(Qload);
    Sload_mean = mean(Sload);
end


%% 14. Final-pole voltage and voltage drop summary

end_voltage_available = ...
    has_signal(out,'Vend_A') && ...
    has_signal(out,'Vend_B') && ...
    has_signal(out,'Vend_C');

Vend_mag = [];
Vend_mean = [NaN NaN NaN];
Vdrop_mean = [NaN NaN NaN];
Vdrop_percent = [NaN NaN NaN];
Vend_min = NaN;
VUF_end_max = NaN;

if end_voltage_available

    [Vend_A,~] = get_signal(out,'Vend_A');
    [Vend_B,~] = get_signal(out,'Vend_B');
    [Vend_C,~] = get_signal(out,'Vend_C');

    Vend_mag = [abs(Vend_A(:)), ...
                abs(Vend_B(:)), ...
                abs(Vend_C(:))];

    % Use common number of samples
    ne = min(size(Vend_mag,1),size(Vabc_mag,1));

    Vend_mag = Vend_mag(1:ne,:);
    Vsource_mag = Vabc_mag(1:ne,:);

    % Average voltage magnitudes
    Vend_mean = mean(Vend_mag,1);
    Vsource_mean = mean(Vsource_mag,1);

    % Transformer-to-final-pole voltage magnitude drop
    Vdrop = Vsource_mag - Vend_mag;

    Vdrop_mean = mean(Vdrop,1);

    % Percentage voltage drop relative to transformer voltage
    Vdrop_percent = ...
        (Vdrop_mean ./ Vsource_mean)*100;

    Vend_min = min(Vend_mag(:));

    % Final-pole voltage unbalance factor
    a = exp(1j*2*pi/3);

    Vae = Vend_mag(:,1);
    Vbe = Vend_mag(:,2);
    Vce = Vend_mag(:,3);

    V1_end = (Vae+a*Vbe+a^2*Vce)/3;
    V2_end = (Vae+a^2*Vbe+a*Vce)/3;

    VUF_end = zeros(ne,1);
    valid_end = abs(V1_end)>0;

    VUF_end(valid_end) = ...
        abs(V2_end(valid_end))./abs(V1_end(valid_end))*100;

    VUF_end_max = max(VUF_end);
end

%% 15. Display simulated electrical indicators

disp(' ');
disp('========================================');
disp('     SIMULATED ELECTRICAL INDICATORS');
disp('========================================');

fprintf('Average current imbalance : %.3f %%\n',UI_mean);
fprintf('Maximum current imbalance : %.3f %%\n',UI_max);

fprintf('Average neutral current   : %.3f A\n',In_mean);
fprintf('Maximum neutral current   : %.3f A\n',In_max);

fprintf('Average VUF               : %.3f %%\n',VUF_mean);
fprintf('Maximum VUF               : %.3f %%\n',VUF_max);

fprintf('Average transformer loading : %.2f %%\n',loading_mean);
fprintf('Maximum transformer loading : %.2f %%\n',loading_max);

if ~isnan(Pload_mean)
    fprintf('Average active power      : %.2f W\n',Pload_mean);
    fprintf('Average reactive power    : %.2f var\n',Qload_mean);
    fprintf('Average apparent power    : %.2f VA\n',Sload_mean);
end

if end_voltage_available
    fprintf('Average final voltage A   : %.3f V\n',Vend_mean(1));
    fprintf('Average final voltage B   : %.3f V\n',Vend_mean(2));
    fprintf('Average final voltage C   : %.3f V\n',Vend_mean(3));
    fprintf('Minimum final voltage     : %.3f V\n',Vend_min);
    fprintf('Maximum final VUF         : %.3f %%\n',VUF_end_max);
end

%% 16. Save all numerical results

simulated_results = table( ...
    t,Iabc_mag(:,1),Iabc_mag(:,2),Iabc_mag(:,3), ...
    I_avg_sim,I_dev_sim(:,1),I_dev_sim(:,2),I_dev_sim(:,3), ...
    neutral_current,UI_sim,VUF_sim,transformer_loading, ...
    'VariableNames',{ ...
    'Time_s','IA_A','IB_A','IC_A','AverageCurrent_A', ...
    'Deviation_A_A','Deviation_B_A','Deviation_C_A', ...
    'NeutralCurrent_A','CurrentImbalance_percent', ...
    'VUF_percent','TransformerLoading_percent'});

writetable(simulated_results, ...
    fullfile(out_dir,'simulated_feeder_results.csv'));

if end_voltage_available
    end_voltage_table = array2table(Vend_mag, ...
        'VariableNames',{'VA_V','VB_V','VC_V'});

    writetable(end_voltage_table, ...
        fullfile(out_dir,'final_pole_voltage_results.csv'));
end

save(fullfile(out_dir,'household_results.mat'), ...
    'T','phase_summary','simulated_results', ...
    'I_hh','P_phase','Q_phase','S_phase','I_phase', ...
    'I_avg','I_deviation','I_signed_deviation', ...
    'I_max_deviation','current_imbalance_percent', ...
    'UI_sim','neutral_current','VUF_sim', ...
    'transformer_loading','Pload','Qload','Vend_mag', ...
    'scenario_case');

%% 17. Save consolidated summary

summary_file = fullfile(out_dir,'summary.txt');
fid = fopen(summary_file,'w');

fprintf(fid,'LV DISTRIBUTION FEEDER RESULTS\n');
fprintf(fid,'========================================\n');
fprintf(fid,'Scenario: %s\n\n',char(scenario_case));

fprintf(fid,'HOUSEHOLD-BASED LOAD ESTIMATES\n');
fprintf(fid,'----------------------------------------\n');
fprintf(fid,'Total active power = %.2f W\n',sum(P_phase));
fprintf(fid,'Total reactive power = %.2f var\n',sum(Q_phase));
fprintf(fid,'Total apparent power = %.2f VA\n', ...
    hypot(sum(P_phase),sum(Q_phase)));

fprintf(fid,'\nPHASE EQUIVALENT CURRENTS (RMS)\n');
fprintf(fid,'----------------------------------------\n');

fprintf(fid,'Phase A = %.3f A\n',I_phase(1));
fprintf(fid,'Phase B = %.3f A\n',I_phase(2));
fprintf(fid,'Phase C = %.3f A\n',I_phase(3));
fprintf(fid,'Average phase current = %.3f A\n',I_avg);

fprintf(fid,'\nESTIMATED CURRENT IMBALANCE\n');
fprintf(fid,'----------------------------------------\n');

fprintf(fid,'Phase A deviation = %.3f A\n',I_signed_deviation(1));
fprintf(fid,'Phase B deviation = %.3f A\n',I_signed_deviation(2));
fprintf(fid,'Phase C deviation = %.3f A\n',I_signed_deviation(3));

fprintf(fid,'Maximum absolute deviation = %.3f A\n',I_max_deviation);
fprintf(fid,'Estimated current imbalance = %.2f %%\n', ...
    current_imbalance_percent);

fprintf(fid,'\nSIMULATED ELECTRICAL INDICATORS\n');
fprintf(fid,'----------------------------------------\n');

fprintf(fid,'Average current imbalance = %.3f %%\n',UI_mean);
fprintf(fid,'Maximum current imbalance = %.3f %%\n',UI_max);

fprintf(fid,'Average neutral current = %.3f A\n',In_mean);
fprintf(fid,'Maximum neutral current = %.3f A\n',In_max);

fprintf(fid,'Average VUF = %.3f %%\n',VUF_mean);
fprintf(fid,'Maximum VUF = %.3f %%\n',VUF_max);

fprintf(fid,'Average transformer loading = %.2f %%\n',loading_mean);
fprintf(fid,'Maximum transformer loading = %.2f %%\n',loading_max);

if ~isnan(Pload_mean)
    fprintf(fid,'\nSIMULATED POWER MEASUREMENTS\n');
    fprintf(fid,'----------------------------------------\n');
    fprintf(fid,'Average active power = %.2f W\n',Pload_mean);
    fprintf(fid,'Average reactive power = %.2f var\n',Qload_mean);
    fprintf(fid,'Average apparent power = %.2f VA\n',Sload_mean);
end

if end_voltage_available
    fprintf(fid,'\nFINAL-POLE VOLTAGE AND VOLTAGE DROP\n');
    fprintf(fid,'----------------------------------------\n');

    fprintf(fid,'Average transformer voltage A = %.3f V\n',Vsource_mean(1));
    fprintf(fid,'Average transformer voltage B = %.3f V\n',Vsource_mean(2));
    fprintf(fid,'Average transformer voltage C = %.3f V\n',Vsource_mean(3));

    fprintf(fid,'\nAverage final-pole voltage:\n');
    fprintf(fid,'Phase A = %.3f V\n',Vend_mean(1));
    fprintf(fid,'Phase B = %.3f V\n',Vend_mean(2));
    fprintf(fid,'Phase C = %.3f V\n',Vend_mean(3));

    fprintf(fid,'\nAverage voltage drop:\n');
    fprintf(fid,'Phase A = %.3f V (%.2f %%)\n',Vdrop_mean(1),Vdrop_percent(1));
    fprintf(fid,'Phase B = %.3f V (%.2f %%)\n',Vdrop_mean(2),Vdrop_percent(2));
    fprintf(fid,'Phase C = %.3f V (%.2f %%)\n',Vdrop_mean(3),Vdrop_percent(3));

    fprintf(fid,'\nMinimum final-pole phase voltage = %.3f V\n',Vend_min);
    fprintf(fid,'Maximum final-pole VUF = %.3f %%\n',VUF_end_max);
end

fclose(fid);

%% 18. Completion message

disp(' ');
disp('========================================');
disp('       RESULTS GENERATED SUCCESSFULLY');
disp('========================================');

fprintf('Scenario: %s\n',char(scenario_case));
fprintf('Results saved in: %s\n',out_dir);


%% LOCAL HELPER FUNCTIONS

function tf = has_signal(out,name)
    tf = false;
    try
        out.(name);
        tf = true;
    catch
        tf = false;
    end
end


function [data,t] = get_signal(out,name)

    raw = out.(name);
    t = [];

    if isa(raw,'timeseries')
        data = raw.Data;
        t = raw.Time;

    elseif isa(raw,'Simulink.SimulationData.Signal')
        data = raw.Values.Data;
        t = raw.Values.Time;

    elseif isstruct(raw) && isfield(raw,'signals') ...
            && isfield(raw,'time')
        data = raw.signals.values;
        t = raw.time;

    elseif isnumeric(raw)
        data = raw;

    else
        error('Unsupported signal format: %s',name);
    end

    data = squeeze(data);

    if isempty(t)
        try
            t = out.tout;
        catch
            t = (0:size(data,1)-1)';
        end
    end

    t = t(:);

    if size(data,1) ~= numel(t) && size(data,2)==numel(t)
        data = data.';
    end

    if size(data,1) ~= numel(t)
        error('Time and data dimensions do not match for %s.',name);
    end
end


function data = three_phase_matrix(data)

    if isvector(data) && numel(data)==3
        data = reshape(data,1,3);
    elseif size(data,2)==3
        % Already N-by-3
    elseif size(data,1)==3
        data = data.';
    else
        error('Three-phase data must contain three channels.');
    end
end
