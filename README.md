# Formula Student EV – Tractive System Accumulator Container (TSAC) Electro-Thermal Model

A coupled electro-thermal and safety simulation model of a **600V High-Voltage Formula Student Electric Vehicle battery pack**, developed in **MATLAB/Simulink**. The architecture is designed in compliance with **FS Rules (EV 4.1.1, EV 5.3.4, EV 5.7.2)** for dynamic track load profiling, thermal management analysis, and Accumulator Management System (AMS) power derating and precharge logic.

![Simulink Model Architecture](docs/architecture_diagram.png)

---

## 1. Accumulator Specifications & Topology

The pack is configured in a **144s2p** topology (288 cells total), divided into **6 galvanically isolated segments** (`24s2p` per segment) to comply with the maximum segment voltage limit of `< 120 V DC` and maximum tractive system voltage of `< 600 V DC`.

| Parameter | Value | FS Rule / Notes |
| :--- | :--- | :--- |
| **Cell Chemistry / Reference** | Li-Ion Pouch (`6.6 Ah`, `3.7 V` nom) | Modeled after Melasta 6.6Ah / Molicel P45B |
| **Pack Configuration** | `144s2p` (6 Segments × `24s2p`) | Complies with EV 5.3.4 (`< 120V` / segment) |
| **Maximum Pack Voltage** | `597.6 V` (`4.15 V`/cell) | Complies with EV 4.1.1 (`< 600 V` max) |
| **Nominal Pack Voltage** | `532.8 V` (`3.70 V`/cell) | — |
| **Cut-off Pack Voltage** | `432.0 V` (`3.00 V`/cell) | Under-voltage protection threshold |
| **Total Stored Energy** | `~7.03 kWh` | Nominal capacity `13.2 Ah` |
| **Total Cell Mass** | `36.29 kg` | `288 cells × 0.126 kg` |

---

## 2. Modeling Methodology

The closed-loop Simulink model (`FS_TSAC_MODEL.slx`) consists of four coupled subsystems:

1. **`Driver_Inverter_Load`**: Simulates dynamic track acceleration pulses alongside **Regenerative Braking** (`-25 kW` braking pulses, capped at `-35 kW`), bounded dynamically by the AMS allowable power limit (`P_allowed_W`).
2. **`Electro_Model` (1-RC Thevenin Equivalent)**:
   * Models instantaneous ohmic voltage drop via a **2D Lookup Table `R0(SOC, T_cell)`** capturing resistance rise at low SOC and cold start conditions, combined with polarization dynamics ($R_1 = 0.8\text{ m}\Omega$, $C_1 = 2500\text{ F}$).
   * Non-linear Open-Circuit Voltage ($OCV$) mapped via a 12-point 1D Lookup Table against State of Charge ($SOC$).
3. **`Thermal_Cooling` (Lumped-Parameter Thermal Model)**:
   * Computes Joule heat generation and convective heat rejection to maintain cell temperature below the **60°C FS rule limit**:

   $$\dot{Q}_{\text{gen}} = I_{\text{cell}}^2 R_0(SOC, T) + \frac{V_{C1}^2}{R_1}, \qquad \dot{Q}_{\text{cool}} = hA \cdot (T_{\text{cell}} - T_{\text{amb}})$$

4. **`AMS_Safety_Precharge`**:
   * Implements closed-loop **Voltage & Thermal Power Derating**, smoothly scaling down allowable inverter power (`P_allowed_W`) when $V_{\text{pack}} < 460\text{ V}$ or $T_{\text{cell}} > 52^\circ\text{C}$ to prevent hard cut-offs during endurance runs.
   * Models the Inverter DC-Link precharge circuit ($R_{\text{precharge}} = 150\ \Omega$, $C_{\text{inverter}} = 500\ \mu\text{F}$, $\tau = 75\text{ ms}$) and discharge circuit ($R_{\text{discharge}} = 2\text{ k}\Omega$) per **EV 5.7.2**, alongside hard fault trip logic (OV, UV, OC, OT).

---

## 3. Simulation Results

![Simulation Results](docs/simulation_results.png)

* **Regenerative Braking & Voltage Recovery:** Negative current spikes during braking events induce momentary terminal voltage recovery and energy recuperation across the 1-RC network.
* **AMS Power Derating:** Beyond `t = 1000 s` as terminal voltage drops below `460 V`, the AMS smoothly derates tractive power, extending run duration up to `1500 s` without triggering a hard under-voltage trip.
* **Thermal Stability:** Cell temperature stabilizes around `~40°C` under derated operation, remaining well within the `60°C` FS safety limit.

---

## 4. How to Run

1. Clone the repository:
   ```bash
   git clone [https://github.com/giorgos-spili/FS_EV_TSAC_ElectroThermal_Model.git](https://github.com/giorgos-spili/FS_EV_TSAC_ElectroThermal_Model.git)
