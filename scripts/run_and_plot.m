%% run_and_plot.m - Runs the TSAC simulation and exports publication-ready plots
clear; clc; close all;

% 1. Load parameters (from scripts/ folder)
run('init_tsac.m');

% 2. Run Simulink Model (from ../model/ folder)
modelName = 'FS_TSAC_MODEL';
load_system(['../model/', modelName]);
simOut = sim(modelName);

% 3. Extract logged signals
logs = simOut.logsout;
V_pack   = logs.getElement('V_pack').Values;
I_pack   = logs.getElement('I_pack').Values;
SOC      = logs.getElement('SOC').Values;
T_cell_C = logs.getElement('T_cell_C').Values;

% 4. Generate High-Res Figure for GitHub README
fig = figure('Color', 'w', 'Position', [100, 100, 1000, 750]);

subplot(4,1,1);
plot(V_pack.Time, V_pack.Data, 'LineWidth', 1.5, 'Color', '#0072BD');
ylabel('V_{pack} [V]', 'FontWeight', 'bold');
title('Formula Student EV TSAC - Coupled Electro-Thermal Simulation (144s2p)', 'FontSize', 12);
grid on; ylim([400 620]);

subplot(4,1,2);
plot(I_pack.Time, I_pack.Data, 'LineWidth', 1.2, 'Color', '#D95319');
ylabel('I_{pack} [A]', 'FontWeight', 'bold');
grid on;

subplot(4,1,3);
plot(SOC.Time, SOC.Data * 100, 'LineWidth', 1.5, 'Color', '#77AC30');
ylabel('SOC [%]', 'FontWeight', 'bold');
grid on; ylim([0 105]);

subplot(4,1,4);
plot(T_cell_C.Time, T_cell_C.Data, 'LineWidth', 1.5, 'Color', '#A2142F');
ylabel('T_{cell} [°C]', 'FontWeight', 'bold');
xlabel('Time [s]', 'FontWeight', 'bold');
yline(60, '--r', 'FS Max Temp Limit (60°C)', 'LineWidth', 1.2);
grid on; ylim([20 65]);

% 5. Export both plots and Simulink architecture diagram to ../docs/
if ~exist('../docs', 'dir'), mkdir('../docs'); end
exportgraphics(fig, '../docs/simulation_results.png', 'Resolution', 300);
print(['-s', modelName], '-dpng', '-r300', '../docs/architecture_diagram.png');

disp('Simulation complete. Results and architecture diagram saved to ../docs/');