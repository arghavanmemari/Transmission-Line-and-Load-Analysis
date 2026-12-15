# Transmission Line Parameters and Three-Phase Load / P–V Curve Analysis

Two **Power Systems Analysis** coursework assignments in MATLAB and Simulink covering bundled-conductor overhead line parameter calculation and three-phase P–V curve simulations under inductive (`R–L`) and capacitive (`R–C`) loads:

| Folder | Topic | Tools & Concepts |
|---|---|---|
| [`bundle-line-parameters/`](bundle-line-parameters/) | Per-unit-length inductance and capacitance for a horizontal 3-phase bundled-conductor line (`n = 2, 3, 4`) | MATLAB (`inputdlg`), `GMD`, `GMR_L`, `GMR_C`, manual calculation check |
| [`pv-curve-rl-rc-loads/`](pv-curve-rl-rc-loads/) | Three-phase radial network model, impedance sweep, and P–V nose curves under variable `R–L` and `R–C` loads | Simulink / Simscape Electrical (`powergui`, `sim`), transformers, voltage stability |

Each folder includes the MATLAB script (and Simulink model for Part 2), the original Persian assignment report (`report-fa.pdf`), and an `images/` folder with figures and screenshots from the report.

---

## 1. Bundled-Conductor Transmission Line Parameters

Folder: [`bundle-line-parameters/`](bundle-line-parameters/)

![MATLAB script and parameter input dialog](bundle-line-parameters/images/parameter-input-dialog.png)

### Equations Used

[`bundle_line_parameters.m`](bundle-line-parameters/bundle_line_parameters.m) computes the per-phase series inductance $L$ ($\text{H/m}$) and shunt capacitance to neutral $C$ ($\text{F/m}$) of a transposed three-phase line with horizontal phase spacing $(D, D, 2D)$ and $n$-subconductor bundles ($n \in \{2, 3, 4\}$):

1. **Geometric Mean Distance ($\mathrm{GMD}$)** for horizontal spacing $D_{ab} = D$, $D_{bc} = D$, $D_{ac} = 2D$:

   $$\mathrm{GMD} = \sqrt[3]{D \cdot D \cdot 2D} = \sqrt[3]{2}\,D \approx 1.2599\,D$$

2. **Subconductor Self-GMR ($r'$)** for a solid cylindrical conductor of radius $r$ (accounting for internal flux linkage):

   $$r' = e^{-1/4}\,r \approx 0.7788\,r$$

3. **Bundle Geometric Mean Radius** for inductance ($\mathrm{GMR}_L$, using $r'$) and capacitance ($\mathrm{GMR}_C$, using outer radius $r$) with subconductor spacing $d$:

   | Bundle size $n$ | Inductance $\mathrm{GMR}_L$ | Capacitance $\mathrm{GMR}_C$ |
   |---|---|---|
   | $n = 2$ | $\sqrt{r'\,d}$ | $\sqrt{r\,d}$ |
   | $n = 3$ (equilateral) | $\sqrt[3]{r'\,d^2}$ | $\sqrt[3]{r\,d^2}$ |
   | $n = 4$ (square, $2^{1/8} \approx 1.09$) | $1.09\,\sqrt[4]{r'\,d^3}$ | $1.09\,\sqrt[4]{r\,d^3}$ |

4. **Per-Unit-Length Inductance and Capacitance** ($\varepsilon_0 = 8.854 \times 10^{-12}\ \text{F/m}$):

   $$L = 2 \times 10^{-7}\,\ln\!\left(\frac{\mathrm{GMD}}{\mathrm{GMR}_L}\right)\ \text{H/m}, \qquad C = \frac{2\pi\varepsilon_0}{\ln\!\left(\dfrac{\mathrm{GMD}}{\mathrm{GMR}_C}\right)}\ \text{F/m}$$

### Manual Calculations (Without MATLAB)

Given parameters for the 4-subconductor bundle test case:
- Phase spacing: $D = 1\ \text{m}$
- Bundle subconductor spacing: $d = 0.4\ \text{m}$
- Subconductor radius: $r = 0.05\ \text{m}$
- Number of subconductors per bundle: $n = 4$

Step-by-step calculation:

- **Subconductor self-GMR:**

  $$r' = e^{-1/4}\,r \approx 0.7788\,r = 0.0389\ \text{m}$$

- **Geometric Mean Distance:**

  $$\mathrm{GMD} = \sqrt[3]{D \times D \times 2D} = 1.26\ \text{m}$$

- **Inductance GMR:**

  $$\mathrm{GMR}_L = 1.09 \sqrt[4]{r' \times d^3} = 0.243\ \text{m}$$

- **Capacitance GMR:**

  $$\mathrm{GMR}_C = 1.09 \sqrt[4]{r \times d^3} = 0.259\ \text{m}$$

- **Per-phase inductance:**

  $$L = 2 \times 10^{-7} \ln\!\left(\frac{\mathrm{GMD}}{\mathrm{GMR}_L}\right) = 3.29161 \times 10^{-7}\ \text{H/m}$$

- **Per-phase capacitance:**

  $$C = \frac{2\pi\varepsilon_0}{\ln\!\left(\dfrac{\mathrm{GMD}}{\mathrm{GMR}_C}\right)} = 3.51943 \times 10^{-11}\ \text{F/m}$$

#### Comparison with MATLAB Output

![Command Window output](bundle-line-parameters/images/command-window-output.png)

| Quantity | Manual Calculation (Without MATLAB) | MATLAB Command Window Output |
|---|---|---|
| $r'$ | $0.0389\ \text{m}$ | $0.03894\ \text{m}$ |
| $\mathrm{GMD}$ | $1.26\ \text{m}$ | $1.2599\ \text{m}$ |
| $\mathrm{GMR}_L$ | $0.243\ \text{m}$ | $0.2435\ \text{m}$ |
| $\mathrm{GMR}_C$ | $0.259\ \text{m}$ | $0.2586\ \text{m}$ |
| **Inductance $L$** | $3.29161 \times 10^{-7}\ \text{H/m}$ | **$3.2870 \times 10^{-7}\ \text{H/m}$** |
| **Capacitance $C$** | $3.51943 \times 10^{-11}\ \text{F/m}$ | **$3.5187 \times 10^{-11}\ \text{F/m}$** |

*(The slight difference in the 4th significant digit comes from rounding $\mathrm{GMD}$, $\mathrm{GMR}_L$, and $\mathrm{GMR}_C$ to 2–3 decimal places in the manual calculation.)*

---

## 2. Three-Phase P–V Curve Simulation (`R–L` vs. `R–C` Loads)

Folder: [`pv-curve-rl-rc-loads/`](pv-curve-rl-rc-loads/)

### Simulink Model (`untitled1.slx`)

The Simulink model [`untitled1.slx`](pv-curve-rl-rc-loads/untitled1.slx) simulates a radial three-phase $60\ \text{Hz}$ network in Simscape Electrical (Specialized Power Systems) with a discrete Tustin/Backward Euler solver (`Ts = 50 µs`):

1. **Three-Phase Source:** Positive-sequence source at $381\ \text{V}_{\text{LL,rms}}$ ($220\ \text{V}_{\text{LN,rms}}$, $0^\circ$, $60\ \text{Hz}$).
2. **Step-Up Transformer ($T_1$):** Three-phase $\text{Yg–Yg}$ transformer, $30\ \text{kVA}$, $60\ \text{Hz}$, $240\ \text{V} / 480\ \text{V}$, leakage reactance $X_1 = X_2 = 0.1\ \text{pu}$, magnetizing branch $R_m = L_m = 500\ \text{pu}$.
3. **Line Impedance:** Three-phase resistive branch ($R_{\text{line}} = 2\ \Omega/\text{phase}$).
4. **Step-Down Transformer ($T_2$):** Three-phase $\text{Yg–Yg}$ transformer, $20\ \text{kVA}$, $60\ \text{Hz}$, $460\ \text{V} / 115\ \text{V}$, leakage reactance $X_1 = X_2 = 0.1\ \text{pu}$, magnetizing branch $R_m = L_m = 500\ \text{pu}$.
5. **Measurements:** Three-phase V–I Measurement feeding a `Power (3ph, Phasor)` block (logging three-phase active power `p`) and a phase-to-ground True-RMS meter at $60\ \text{Hz}$ (logging load phase RMS voltage `v`).
6. **Variable Load:** Per-phase `Variable Resistor` (`R`) in series with either a `Variable Inductor` (`L`) or `Variable Capacitor` (`C`), grounded neutral ($\text{Yg}$).

> [!NOTE]
> Each variable block has a $10\ \text{G}\Omega$ (`1e10 Ω`) parallel resistor because Simscape Electrical models `Variable Resistor`, `Variable Inductor`, and `Variable Capacitor` blocks internally as controlled current sources. Putting two current-source blocks directly in series causes a state-space topology error, which the $10\ \text{G}\Omega$ shunt avoids without affecting the results.

---

### Part A — Inductive (`R–L`) Load Sweep

![Simulink model – inductive R-L load](pv-curve-rl-rc-loads/images/simulink-circuit-rl-load.png)

For a lagging per-phase base impedance $Z_{\text{base}} = 0.9 + j0.2\ \Omega$ at $f = 60\ \text{Hz}$:

$$L_{\text{base}} = \frac{X_L}{2\pi f} = \frac{0.2}{2\pi \times 60} \approx 5.305 \times 10^{-4}\ \text{H} \approx 0.00053\ \text{H}$$

[`pv_curve_rl_load.m`](pv-curve-rl-rc-loads/pv_curve_rl_load.m) scales $R$ and $L$ over $N = 40$ steps using $k = 0.01 : 0.5 : 20$:

- `R_values = (0.01:0.5:20) * 0.9` $\Omega$
- `L_values = (0.01:0.5:20) * 0.00053` $\text{H}$

![P-V curve under inductive R-L load](pv-curve-rl-rc-loads/images/pv-curve-rl-load.png)

### Part B — Capacitive (`R–C`) Load Sweep

![Simulink model – capacitive R-C load](pv-curve-rl-rc-loads/images/simulink-circuit-rc-load.png)

For a capacitive reactance magnitude of $0.2\ \Omega$ at $f = 60\ \text{Hz}$:

$$C_{\text{base}} = \frac{1}{2\pi f X_C} = \frac{1}{2\pi \times 60 \times 0.2} \approx 0.01326\ \text{F} \approx 0.0133\ \text{F}$$

Replacing the `Variable Inductor` blocks with `Variable Capacitor` blocks driven by `C_values = (0.01:0.5:20) * 0.0133` $\text{F}$ gives the capacitive P–V curve:

![P-V curve under capacitive R-C load](pv-curve-rl-rc-loads/images/pv-curve-rc-load.png)

Report script screenshots: [R–L sweep script](pv-curve-rl-rc-loads/images/matlab-sweep-script-rl-load.png) · [R–C sweep script](pv-curve-rl-rc-loads/images/matlab-sweep-script-rc-load.png)

---

### `R–L` vs. `R–C` Comparison

| Property | Inductive (`R–L`) Load | Capacitive (`R–C`) Load |
|---|---|---|
| Reactive power | Absorbs reactive power ($Q > 0$) | Supplies reactive power ($Q < 0$) |
| Load bus voltage range | Drops from $108.8\ \text{V}$ down to $< 5\ \text{V}$ on the lower branch | Stays supported around $98.8\text{–}111.2\ \text{V}$ |
| Peak active power ($P_{\max}$) | $\approx 18.5\ \text{kW}$ (nose point near $V \approx 77\ \text{V}$) | $\approx 22.6\ \text{kW}$ (nose point near $V \approx 109\ \text{V}$) |
| Voltage behavior | Earlier power limit and steeper voltage drop | Higher maximum power transfer and flatter voltage profile |

- As load impedance decreases, current rises and the voltage drop across the line resistance and transformer leakage reactances pulls the load voltage down nonlinearly, producing the P–V nose curve.
- A sweep step of $\Delta k = 0.5$ ($40$ Simulink runs) was used to keep simulation runtime reasonable; a finer step such as `0.01:0.05:20` gives a smoother curve around the nose point at the cost of longer runtime.

---

## How to Run

### 1. Bundled-Conductor Parameters (`bundle-line-parameters/`)
1. Open MATLAB and run [`bundle-line-parameters/bundle_line_parameters.m`](bundle-line-parameters/bundle_line_parameters.m).
2. Enter values for $D$, $n \in \{2, 3, 4\}$, $d$, and $r$ in the input dialog (or click **OK** for the default 4-bundle test case) to print `GMD`, `GMR_L`, `GMR_C`, `Inductance`, and `Capacitance`.

### 2. Three-Phase P–V Curve Sweep (`pv-curve-rl-rc-loads/`)
1. Requires MATLAB, **Simulink**, and **Simscape Electrical** (Specialized Power Systems).
2. Keep [`untitled1.slx`](pv-curve-rl-rc-loads/untitled1.slx) in the same folder as [`pv_curve_rl_load.m`](pv-curve-rl-rc-loads/pv_curve_rl_load.m) (`sim('untitled1', ...)` calls this model name directly).
3. Run `pv_curve_rl_load` to execute the 40-step sweep and plot the inductive P–V curve.
4. For the capacitive (`R–C`) case, replace the three `Variable Inductor` blocks in `untitled1.slx` with `Variable Capacitor` blocks driven by workspace variable `C`, and set `C_values = (0.01:0.5:20) * 0.0133` in the loop.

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
│       ├── parameter-input-dialog.png
│       └── command-window-output.png
└── pv-curve-rl-rc-loads/
    ├── pv_curve_rl_load.m                     # 40-point Simulink sweep & P-V plot
    ├── untitled1.slx                          # Three-phase Simulink model
    ├── report-fa.pdf                          # Original assignment report (Persian)
    └── images/
        ├── simulink-circuit-rl-load.png
        ├── pv-curve-rl-load.png
        ├── matlab-sweep-script-rl-load.png
        ├── simulink-circuit-rc-load.png
        ├── pv-curve-rc-load.png
        └── matlab-sweep-script-rc-load.png
```

## Author

**Arghavan Memari**
