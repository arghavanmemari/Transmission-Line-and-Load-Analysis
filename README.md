# Transmission Line Parameters and Three-Phase Load / P–V Curve Analysis

Two **Power Systems Analysis** MATLAB & Simulink assignments covering overhead bundled-conductor transmission line parameter computation and three-phase P–V curve / voltage stability simulation under inductive (`R–L`) and capacitive (`R–C`) loads:

| Folder | Topic | Tools & Key Concepts |
|---|---|---|
| [`bundle-line-parameters/`](bundle-line-parameters/) | Per-unit-length inductance and capacitance calculation for horizontal 3-phase bundled-conductor overhead lines (`n = 2, 3, 4`) | MATLAB (`inputdlg`), `GMD`, `GMR_L`, `GMR_C`, analytical verification |
| [`pv-curve-rl-rc-loads/`](pv-curve-rl-rc-loads/) | Three-phase power system modeling, parameter sweep, P–V nose curves, and voltage stability comparison under variable `R–L` and `R–C` loads | Simulink / Simscape Electrical (`powergui`, `sim`), transformers, P–V stability |

Each subfolder contains the cleaned MATLAB script (and Simulink model where applicable), the original Persian report (`report-fa.pdf`), and an `images/` directory preserving all circuit diagrams, simulation plots, workspace screenshots, and hand-calculation verifications extracted at native resolution.

---

## 1. Bundled-Conductor Transmission Line Parameters

Folder: [`bundle-line-parameters/`](bundle-line-parameters/)

![MATLAB script and parameter input dialog](bundle-line-parameters/images/parameter-input-dialog.png)

### Formulation

[`bundle_line_parameters.m`](bundle-line-parameters/bundle_line_parameters.m) computes the per-phase series inductance $L$ (in $\text{H/m}$) and shunt capacitance to neutral $C$ (in $\text{F/m}$) of a transposed three-phase overhead transmission line with horizontal phase spacing $(D, D, 2D)$ and symmetrical $n$-subconductor bundles ($n \in \{2, 3, 4\}$):

1. **Geometric Mean Distance ($\mathrm{GMD}$)** for horizontal phase spacing $D_{ab} = D$, $D_{bc} = D$, $D_{ac} = 2D$:

   $$\mathrm{GMD} = \sqrt[3]{D \cdot D \cdot 2D} = \sqrt[3]{2}\,D \approx 1.2599\,D$$

2. **Subconductor Self-GMR ($r'$)** accounting for internal magnetic flux linkage of a solid cylindrical conductor of radius $r$:

   $$r' = r\,e^{-1/4} \approx 0.7788\,r$$

3. **Bundle Geometric Mean Radius** for inductance ($\mathrm{GMR}_L$, using $r'$) and capacitance ($\mathrm{GMR}_C$, using actual outer radius $r$) with adjacent subconductor spacing $d$:

   | Bundle size $n$ | Inductance $\mathrm{GMR}_L$ | Capacitance $\mathrm{GMR}_C$ |
   |---|---|---|
   | $n = 2$ | $\sqrt{r'\,d}$ | $\sqrt{r\,d}$ |
   | $n = 3$ (equilateral) | $\sqrt[3]{r'\,d^2}$ | $\sqrt[3]{r\,d^2}$ |
   | $n = 4$ (square, $2^{1/8} \approx 1.09$) | $1.09\,\sqrt[4]{r'\,d^3}$ | $1.09\,\sqrt[4]{r\,d^3}$ |

4. **Per-Unit-Length Inductance and Capacitance** ($\varepsilon_0 = 8.854 \times 10^{-12}\ \text{F/m}$):

   $$L = 2 \times 10^{-7}\,\ln\!\left(\frac{\mathrm{GMD}}{\mathrm{GMR}_L}\right)\ \text{H/m}, \qquad C = \frac{2\pi\varepsilon_0}{\ln\!\left(\dfrac{\mathrm{GMD}}{\mathrm{GMR}_C}\right)}\ \text{F/m}$$

### Benchmark Results & Analytical Verification

Default test case: $D = 1\ \text{m}$, $n = 4$ subconductors, $d = 0.4\ \text{m}$, $r = 0.05\ \text{m}$:

| Quantity | MATLAB Output | Hand Calculation |
|---|---|---|
| $r'$ | $0.03894\ \text{m}$ | $0.0389\ \text{m}$ |
| $\mathrm{GMD}$ | $1.2599\ \text{m}$ | $1.26\ \text{m}$ |
| $\mathrm{GMR}_L$ | $0.2435\ \text{m}$ | $0.243\ \text{m}$ |
| $\mathrm{GMR}_C$ | $0.2586\ \text{m}$ | $0.259\ \text{m}$ |
| **Inductance $L$** | **$3.2870 \times 10^{-7}\ \text{H/m}$** ($0.3287\ \text{mH/km}$) | $3.2916 \times 10^{-7}\ \text{H/m}$ |
| **Capacitance $C$** | **$3.5187 \times 10^{-11}\ \text{F/m}$** ($35.19\ \text{nF/km}$) | $3.5194 \times 10^{-11}\ \text{F/m}$ |

*(The minor 4th-significant-digit difference between MATLAB and hand calculation comes solely from rounding $\mathrm{GMD}$ and $\mathrm{GMR}$ to 2–3 decimal places on paper.)*

| Command Window Output | Handwritten Analytical Derivation |
|---|---|
| ![Command Window output](bundle-line-parameters/images/command-window-output.png) | ![Hand calculation verification](bundle-line-parameters/images/hand-calculation-verification.png) |

---

## 2. Three-Phase P–V Curve & Voltage Stability Analysis (`R–L` vs. `R–C` Loads)

Folder: [`pv-curve-rl-rc-loads/`](pv-curve-rl-rc-loads/)

### System Architecture (`untitled1.slx`)

The Simulink model [`untitled1.slx`](pv-curve-rl-rc-loads/untitled1.slx) simulates a radial three-phase $60\ \text{Hz}$ power delivery network using the Simscape Electrical Specialized Power Systems discrete Tustin/Backward Euler (TBE) solver (`Ts = 50 µs`):

1. **Three-Phase Source:** Programmable positive-sequence voltage source rated at $381\ \text{V}_{\text{LL,rms}}$ ($220\ \text{V}_{\text{LN,rms}}$, $0^\circ$, $60\ \text{Hz}$).
2. **Step-Up Transformer ($T_1$):** Three-phase two-winding $\text{Yg–Yg}$ transformer, $30\ \text{kVA}$, $60\ \text{Hz}$, $240\ \text{V} / 480\ \text{V}$, leakage reactance $X_1 = X_2 = 0.1\ \text{pu}$, magnetizing branch $R_m = L_m = 500\ \text{pu}$.
3. **Transmission Line:** Three-phase series resistive branch ($R_{\text{line}} = 2\ \Omega/\text{phase}$).
4. **Step-Down Transformer ($T_2$):** Three-phase two-winding $\text{Yg–Yg}$ transformer, $20\ \text{kVA}$, $60\ \text{Hz}$, $460\ \text{V} / 115\ \text{V}$, leakage reactance $X_1 = X_2 = 0.1\ \text{pu}$, magnetizing branch $R_m = L_m = 500\ \text{pu}$.
5. **Measurement Stage:** Three-phase V–I Measurement feeding a `Power (3ph, Phasor)` block (logging three-phase active power `p` to the workspace) and a phase-to-ground True-RMS voltage meter at $60\ \text{Hz}$ (logging load phase RMS voltage `v` to the workspace).
6. **Three-Phase Variable Load:** Per-phase `Variable Resistor` (`R`) in series with either a `Variable Inductor` (`L`) or `Variable Capacitor` (`C`), grounded neutral ($\text{Yg}$).

> [!NOTE]
> **Why each variable element has a $10\ \text{G}\Omega$ (`1e10 Ω`) parallel resistor:** Simscape Electrical Specialized Power Systems models `Variable Resistor`, `Variable Inductor`, and `Variable Capacitor` blocks internally as controlled current sources. Placing two current-source-modeled blocks directly in series produces a topological state-space error; shunting each element with an open-circuit-equivalent $10\ \text{G}\Omega$ resistor resolves the algebraic constraint without affecting circuit accuracy.

---

### Part A — Inductive (`R–L`) Load Sweep

![Simulink model – inductive R-L load](pv-curve-rl-rc-loads/images/simulink-circuit-rl-load.png)

For a lagging (inductive) per-phase base impedance $Z_{\text{base}} = 0.9 + j0.2\ \Omega$ at $f = 60\ \text{Hz}$:

$$L_{\text{base}} = \frac{X_L}{2\pi f} = \frac{0.2}{2\pi \times 60} \approx 5.305 \times 10^{-4}\ \text{H} \approx 0.00053\ \text{H}$$

[`pv_curve_rl_load.m`](pv-curve-rl-rc-loads/pv_curve_rl_load.m) scales $R$ and $L$ across $N = 40$ steps using $k = 0.01 : 0.5 : 20$:

- `R_values = (0.01:0.5:20) * 0.9` $\Omega$
- `L_values = (0.01:0.5:20) * 0.00053` $\text{H}$

![P-V curve under inductive R-L load](pv-curve-rl-rc-loads/images/pv-curve-rl-load.png)

### Part B — Capacitive (`R–C`) Load Sweep

![Simulink model – capacitive R-C load](pv-curve-rl-rc-loads/images/simulink-circuit-rc-load.png)

For a leading (capacitive) reactive component of magnitude $0.2\ \Omega$ at $f = 60\ \text{Hz}$:

$$C_{\text{base}} = \frac{1}{2\pi f X_C} = \frac{1}{2\pi \times 60 \times 0.2} \approx 0.01326\ \text{F} \approx 0.0133\ \text{F}$$

Replacing the `Variable Inductor` blocks with `Variable Capacitor` blocks driven by `C_values = (0.01:0.5:20) * 0.0133` $\text{F}$ produces the capacitive P–V characteristic below:

![P-V curve under capacitive R-C load](pv-curve-rl-rc-loads/images/pv-curve-rc-load.png)

Script & workspace snapshots from the report: [R–L sweep script](pv-curve-rl-rc-loads/images/matlab-sweep-script-rl-load.png) · [R–C sweep script](pv-curve-rl-rc-loads/images/matlab-sweep-script-rc-load.png)

---

### Comparative Analysis & Voltage Stability Findings

| Characteristic | Inductive (`R–L`) Load (Lagging PF) | Capacitive (`R–C`) Load (Leading PF) |
|---|---|---|
| Reactive power exchange | Absorbs reactive power ($Q > 0$) from the grid | Injects reactive power ($Q < 0$) into the grid |
| Voltage drop across network | Severe drop across transformer leakage & line impedance ($108.8\ \text{V}$ down to $< 5\ \text{V}$ on the collapse branch) | Compensated by leading current; bus voltage remains supported within $\approx 98.8\text{–}111.2\ \text{V}$ |
| Maximum active power ($P_{\max}$) | $\approx 18.5\ \text{kW}$ (nose point near $V \approx 77\ \text{V}$) | $\approx 22.6\ \text{kW}$ (nose point near $V \approx 109\ \text{V}$) |
| Stability margin | Earlier power transfer limit and steeper voltage collapse | Higher power transfer capability and improved voltage profile |

- **Nonlinear P–V Relationship:** As load impedance decreases (higher loading), network current rises and the voltage drop across the series line resistance and transformer leakage reactances causes the load bus voltage to fall nonlinearly, forming the classic P–V nose curve.
- **Sampling Resolution:** The sweep step $\Delta k = 0.5$ ($40$ discrete time-domain Simulink runs) was selected to keep total simulation time manageable; reducing the step size (e.g., `0.01:0.05:20`) yields smoother nose curvature at the cost of proportionally longer runtime.

---

## How to Run

### 1. Bundled-Conductor Parameters (`bundle-line-parameters/`)
1. Open MATLAB.
2. Run [`bundle-line-parameters/bundle_line_parameters.m`](bundle-line-parameters/bundle_line_parameters.m).
3. Enter custom values for $D$, $n \in \{2, 3, 4\}$, $d$, and $r$ in the dialog (or click **OK** to run the default 4-bundle benchmark) and read `GMD`, `GMR_L`, `GMR_C`, `Inductance`, and `Capacitance` in the Command Window.

### 2. Three-Phase P–V Curve Sweep (`pv-curve-rl-rc-loads/`)
1. Requires MATLAB, **Simulink**, and **Simscape Electrical** (Specialized Power Systems).
2. Keep [`untitled1.slx`](pv-curve-rl-rc-loads/untitled1.slx) in the same folder as [`pv_curve_rl_load.m`](pv-curve-rl-rc-loads/pv_curve_rl_load.m) (`sim('untitled1', ...)` references this model name directly).
3. Run `pv_curve_rl_load` to execute all 40 simulations and plot the inductive P–V curve.
4. To reproduce the capacitive (`R–C`) curve, swap the three `Variable Inductor` blocks in `untitled1.slx` for `Variable Capacitor` blocks driven by workspace variable `C`, and assign `C_values = (0.01:0.5:20) * 0.0133` inside the sweep loop.

---

## Repository Structure

```text
Transmission-Line-and-Load-Analysis/
├── .gitignore
├── README.md
├── bundle-line-parameters/
│   ├── bundle_line_parameters.m               # GMD, GMR_L, GMR_C, L, and C calculator
│   ├── report-fa.pdf                          # Original assignment report (Persian)
│   └── images/
│       ├── parameter-input-dialog.png         # MATLAB script & interactive dialog
│       ├── command-window-output.png          # Computed L and C console output
│       └── hand-calculation-verification.png  # Handwritten analytical derivation
└── pv-curve-rl-rc-loads/
    ├── pv_curve_rl_load.m                     # 40-point Simulink parameter sweep & P-V plot
    ├── untitled1.slx                          # Three-phase Simulink power system model
    ├── report-fa.pdf                          # Original assignment report (Persian)
    └── images/
        ├── simulink-circuit-rl-load.png       # Simulink diagram (inductive R-L load)
        ├── pv-curve-rl-load.png               # P-V nose curve (inductive R-L load)
        ├── matlab-sweep-script-rl-load.png    # Workspace & script snapshot (R-L)
        ├── simulink-circuit-rc-load.png       # Simulink diagram (capacitive R-C load)
        ├── pv-curve-rc-load.png               # P-V curve (capacitive R-C load)
        └── matlab-sweep-script-rc-load.png    # Workspace & script snapshot (R-C)
```

## Author

**Arghavan Memari**
