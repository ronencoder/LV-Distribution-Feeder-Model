clc;

% Final simulation sample
Vmag = abs(out.Vabc(end,:));
Imag = abs(out.Iabc(end,:));
In_mag = abs(out.In(end));

P = real(out.Pload(end));
Q = real(out.Qload(end));

disp('Phase voltages (V):')
disp(Vmag)

disp('Phase currents (A):')
disp(Imag)

disp('Neutral current (A):')
disp(In_mag)

fprintf('Active Power = %.2f W\n',P);
fprintf('Reactive Power = %.2f var\n',Q);