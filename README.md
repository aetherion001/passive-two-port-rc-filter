# Passive Two-Port RC Filter Design and MATLAB Simulation

A Signal and Systems laboratory project that models, compares, and evaluates two passive RC low-pass two-port networks using MATLAB and ABCD (transmission) parameters.

## Project at a glance

The project investigates how a passive RC network can preserve a useful 1 kHz signal while attenuating unwanted 10 kHz interference. It compares:

- **Design A:** one series-resistor / shunt-capacitor section.
- **Design B:** two cascaded RC sections (a two-section ladder).

The source resistance and finite load resistance are included in the transfer-function model. The MATLAB workflow searches preferred component values, evaluates load variation, checks component tolerances, exports CSV data, and independently validates the selected two-section design using nodal equations.

## Design specifications

| Parameter | Value |
|---|---:|
| Source resistance, `Rs` | 100 Ω |
| Nominal load, `RL` | 10 kΩ |
| Useful-signal condition | `|Vo/Vs| ≥ 0.80` at 1 kHz |
| Interference condition | `|Vo/Vs| ≤ 0.25` at 10 kHz |
| Frequency sweep | 100 Hz–100 kHz |
| Additional loads evaluated | 5 kΩ and 20 kΩ |
| Filter component limit | Maximum four resistors/capacitors |
| Tolerance evaluation | ±5% |

## Main results (as reported)

| Design | Components | Gain at 1 kHz | Gain at 10 kHz |
|---|---|---:|---:|
| Design A: 100 Ω, 470 nF | 2 | 0.848424 | 0.166844 |
| Design B: two 100 Ω / 150 nF sections | 4 | 0.894977 | 0.208778 |

The project report selects **Design B** because it preserves more of the useful 1 kHz signal and has a larger normalized worst-case margin in the reported robustness comparison. Design A uses fewer components and attenuates 10 kHz more strongly, so the preferred topology depends on the design priority.

For the selected Design B, the report gives the following load results:

| Load resistance | Gain at 1 kHz | Gain at 10 kHz |
|---:|---:|---:|
| 5 kΩ | 0.873076 | 0.208167 |
| 10 kΩ | 0.894977 | 0.208778 |
| 20 kΩ | 0.906312 | 0.209081 |

The report also records a simultaneous ±5% corner-screen result across the three loads: minimum 1 kHz gain = **0.861425**, maximum 10 kHz gain = **0.228512**. Its independent nodal calculation at 1 kHz agrees with the ABCD calculation to floating-point precision.

> These numerical results are transcribed from the submitted lab report. Re-run the MATLAB scripts to regenerate the search outputs for your MATLAB installation.

## Theory used

For a series resistor and shunt capacitor:

\[
T_R = \begin{bmatrix}1 & R\\0 & 1\end{bmatrix},
\qquad
T_C = \begin{bmatrix}1 & 0\\sC & 1\end{bmatrix},
\qquad s=j2\pi f.
\]

The cascaded network is represented by:

\[
T = \begin{bmatrix}A&B\\C&D\end{bmatrix}.
\]

Including source resistance `Rs` and load resistance `RL`, the source-to-load voltage gain is:

\[
H(s)=\frac{V_o}{V_s}
=\frac{1}{A+B/R_L+R_s(C+D/R_L)}.
\]

Design A uses `T_A = T_R1 T_C1`; Design B uses `T_B = T_R1 T_C1 T_R2 T_C2`. The report also derives the Z-parameters of Design A under its stated port-current convention.

## Repository structure

```text
passive-two-port-rc-filter/
├── README.md
├── .gitignore
├── src/
│   ├── ECE2108_Final_Robust_Filter.m
│   └── ECE2108_Filter_Plots.m
├── data/
│   ├── DesignA_NominalFeasibleCandidates.csv
│   ├── DesignA_RobustCandidates.csv
│   ├── DesignB_NominalFeasibleCandidates.csv
│   ├── DesignB_RobustCandidates.csv
│   └── original_submitted_csv/   # exact CSV files from the submission
└── docs/
    ├── ECE2108_Passive_Two_Port_Filter_Lab_Report.pdf
    └── ECE2108_Passive_Two_Port_Filter_Lab_Report.docx
```

The four CSV files directly under `data/` have column headers restored from the variable names in the MATLAB script so they can be opened easily in spreadsheet software or loaded as tables. The exact originally submitted CSV files are retained under `data/original_submitted_csv/`.

## How to run

**Requirement:** MATLAB with Base MATLAB functionality. The project does not require Simulink or additional toolboxes.

1. Download or clone this repository.
2. Open MATLAB and set the Current Folder to the repository root.
3. Run the main analysis script:

   ```matlab
   run('src/ECE2108_Final_Robust_Filter.m')
   ```

4. After it finishes, run the plotting script:

   ```matlab
   run('src/ECE2108_Filter_Plots.m')
   ```

The main script searches the component-value grid and writes result CSV files in MATLAB's current folder. The plotting script reads `SelectedDesign_Settings_Final.csv`, creates magnitude/phase plots, and saves two PNG files in the current folder. Run the scripts from the repository root so the generated files are easy to find.

## What the scripts do

### `ECE2108_Final_Robust_Filter.m`

- Defines the source, load, frequency, and gain constraints.
- Builds the ABCD matrix of each RC section.
- Searches preferred resistor and capacitor values for one-section and two-section designs.
- Checks nominal feasibility at 1 kHz and 10 kHz.
- Evaluates all simultaneous ±5% component-tolerance corners across 5 kΩ, 10 kΩ, and 20 kΩ loads.
- Selects a candidate using the normalized robustness margin.
- Exports candidate tables, selected settings, load comparison, and one-at-a-time tolerance results.
- Cross-checks the selected two-section design with independent nodal equations.

### `ECE2108_Filter_Plots.m`

- Plots magnitude and phase from 100 Hz to 100 kHz.
- Compares the one-section and two-section reference designs.
- Shows the selected design under 5 kΩ, 10 kΩ, and 20 kΩ loads.
- Saves the figures as PNG files.

## Reproducibility note

The report's candidate totals and the row counts in the originally supplied CSV snapshots do not match exactly. The report states 10 / 1,649 nominal-feasible candidates and 3 / 334 robust candidates for Designs A / B; the supplied CSV snapshots contain 9 / 1,648 nominal-feasible rows and 2 / 333 robust rows. The source CSVs are preserved unchanged in `data/original_submitted_csv/`. The header-restored copies in `data/` contain the same data rows. Re-running the MATLAB search script is the recommended way to obtain a fresh, internally consistent set of output files.

## Skills demonstrated

- MATLAB scripting and numerical simulation
- Signals and Systems / passive low-pass filter analysis
- Two-port network modelling using ABCD parameters
- Complex-frequency response and magnitude/phase analysis
- Component-value search and constraint checking
- Load sensitivity and tolerance-corner analysis
- Independent nodal-equation validation
- CSV-based result generation and technical documentation

## Academic context

ECE 2108 — Signal and Systems Laboratory, open-ended project. The attached report contains the original project discussion, derivations, tables, and references. Keep the academic context transparent when presenting this work; describe your own contribution accurately.

## Author / contribution

Add or update this section before publishing to state exactly which parts you personally designed, implemented, tested, documented, or presented, and identify any team contributions. Do not claim sole authorship if this was a group project.
