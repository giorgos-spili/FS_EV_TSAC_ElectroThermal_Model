%% init_tsac.m - Run this before simulating the Simulink model
clear; clc;

% 1. Cell Datasheet Parameters (Melasta 6.6Ah Pouch / Molicel P45B)
V_max_cell   = 4.15;    % Max charge cutoff [V]
V_nom_cell   = 3.70;    % Nominal voltage [V]
V_min_cell   = 3.00;    % Under-load cutoff [V]
Cap_Ah       = 6.6;     % Cell capacity [Ah]
R1_cell      = 0.0008;  % Polarization resistance [Ohm]
C1_cell      = 2500;    % Polarization capacitance [F]
Mass_cell    = 0.126;   % Single cell mass [kg]
Cp_cell      = 1000;    % Specific heat capacity [J/(kg*K)]

% 2. Pack Topology (FS EV 4.1.1 & EV 5.3.4 Compliant)
Ns             = 144;   % Total cells in series (144 * 4.15V = 597.6V < 600V)
Np             = 2;     % Cells in parallel
N_segments     = 6;     % 24s2p per segment (24 * 4.15V = 99.6V < 120V)
Mass_pack_cells = Ns * Np * Mass_cell;

% 3. OCV-SOC Lookup Table (1D Breakpoints)
SOC_bp    = [0, 0.05, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0];
OCV_table = [3.00, 3.25, 3.42, 3.55, 3.62, 3.68, 3.74, 3.81, 3.90, 4.00, 4.08, 4.15];

% 4. 2D Lookup Table for Internal Resistance R0(SOC, Temp) [Ohm]
% Rows: SOC_bp_R0 | Columns: Temp_bp_R0 [degC]
SOC_bp_R0  = [0.0, 0.15, 0.50, 1.0];
Temp_bp_R0 = [15, 25, 45, 60];
R0_table   = [
    0.0038, 0.0028, 0.0021, 0.0019;  % SOC = 0% (απότομη άνοδος R0)
    0.0026, 0.0019, 0.0015, 0.0014;  % SOC = 15%
    0.0021, 0.0015, 0.0012, 0.0011;  % SOC = 50% (ονομαστική περιοχή)
    0.0020, 0.0014, 0.0011, 0.0010   % SOC = 100%
];

% 5. Thermal & Cooling Parameters
T_amb      = 25;        % Ambient track temperature [degC]
hA_passive = 4.0;       % Natural convection without fans [W/K]
hA_active  = 18.0;      % Forced air cooling with TSAC fans ON [W/K]

% 6. Precharge, AIRs & AMS Derating Parameters (EV 5.7.2)
R_precharge = 150;      % Precharge resistor [Ohm]
C_inverter  = 0.0005;   % Inverter DC-Link capacitance (500 uF) [F]
R_discharge = 2000;     % Discharge resistor [Ohm]

P_max_limit    = 80000; % FS Max Power Rule Limit (80 kW) [W]
V_derate_start = 460;   % Voltage where power derating begins [V]
V_derate_end   = 435;   % Voltage where power drops to minimum [V]
T_derate_start = 52;    % Temperature where thermal derating begins [degC]
T_derate_end   = 59.5;  % Temperature just below 60C FS cutoff [degC]