%% Three-Phase P-V Curve Sweep (Inductive R-L Load)
% Sweeps variable three-phase R-L load impedance in Simulink model
% 'untitled1.slx' across 40 operating points and plots the load bus
% RMS voltage V versus three-phase active power P.
%
% Note on Part B (Capacitive R-C Load):
% To run the capacitive R-C load case shown in the report, replace the
% Variable Inductor blocks in 'untitled1.slx' with Variable Capacitor
% blocks driven by workspace variable 'C', and use:
%   C_values = (0.01:0.5:20) * 0.0133;
%   assignin('base', 'C', C_values(i));

scriptDir = fileparts(mfilename('fullpath'));
if ~isempty(scriptDir)
    addpath(scriptDir);
end

k_values = 0.01:0.5:20;           % Impedance scaling factor (40 samples)
R_values = k_values * 0.9;        % Per-phase load resistance (Ohm)
L_values = k_values * 0.00053;    % Per-phase load inductance (H) at 60 Hz
N = numel(R_values);

V_out = zeros(N, 1);
P_out = zeros(N, 1);

%% Run Simulink parameter sweep
for i = 1:N
    % Assign current R and L values to the base workspace for untitled1.slx
    assignin('base', 'R', R_values(i));
    assignin('base', 'L', L_values(i));

    % Execute Simulink simulation
    simOut = sim('untitled1', 'SrcWorkspace', 'base');

    % Read logged timeseries outputs (load RMS voltage v and active power p)
    v = simOut.get('v');
    p = simOut.get('p');

    % Record steady-state final values
    V_out(i) = v.Data(end);
    P_out(i) = p.Data(end);
end

%% Plot P-V curve
figure;
plot(P_out, V_out, 'LineWidth', 2);
xlabel('Active Power P (W)');
ylabel('Load Phase RMS Voltage V (V)');
title('P-V Curve under Inductive (R-L) Load');
grid on;
