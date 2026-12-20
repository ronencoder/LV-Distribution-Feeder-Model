# LV Distribution Feeder Modelling and Phase Balancing

**Project:** Three-Phase Load Balancing and Power Quality Improvement in Distribution Networks  
**Focus:** Modelling a Low-Voltage (LV) Distribution Feeder and Investigating Phase Imbalance  
**Platform:** MATLAB / Simulink  
**Status:** Work in Progress

## 1. Project Overview

This project focuses on modelling a three-phase, four-wire low-voltage distribution feeder and investigating phase imbalance caused by uneven distribution of single-phase household loads.

A 50 kVA, 11/0.4 kV distribution transformer supplies a feeder consisting of multiple poles and household connections. The model is developed in MATLAB/Simulink to study phase currents, neutral current, voltage profiles, and the effects of redistributing household loads among the three phases.

The work is being developed progressively, with the long-term objective of investigating practical approaches for load balancing and power quality improvement in distribution networks.

## 2. Week 3 Work

The following activities were carried out during Week 3:

- Developed a three-phase, four-wire LV distribution feeder model in Simulink.
- Modelled a 50 kVA distribution transformer and its associated feeder.
- Configured 10 poles with 30 single-phase household connections.
- Modelled the phase and neutral conductors along the distribution feeder.
- Developed an Excel-based household load dataset containing household ratings and assumed active and reactive power consumption.
- Used MATLAB scripts to initialize system parameters and import household load data into the simulation.
- Developed an initial household phase-allocation arrangement to investigate the effect of redistributing loads among phases.
- Configured voltage and current measurements at selected locations, including the transformer and the final pole.
- Developed MATLAB-based result processing to calculate and present important electrical parameters.

## 3. System Configuration

| Parameter | Description |
|---|---|
| Transformer rating | 50 kVA |
| Transformer voltage | 11 kV / 400 V |
| System frequency | 50 Hz |
| Distribution system | Three-phase, four-wire |
| Number of poles | 10 |
| Number of households | 30 |
| Household connections | Single-phase |
| Feeder length | 400 m (10 spans × 40 m) |
| Conductors | Phase A, Phase B, Phase C and Neutral |

The Simulink model uses a flat top-level structure, with individual electrical components and household connections represented directly in the model.

## 4. Household Load Data

The household load data currently used in the simulation is synthetic/assumed data. It is intended to represent a possible distribution of household consumption and is not based on actual field measurements or a household survey.

An Excel workbook is used to organize:

- Household identification.
- MCB ratings.
- Assumed active power (P).
- Assumed reactive power (Q).
- Initial unbalanced phase allocation.
- Proposed balanced phase allocation.

The dataset is imported into MATLAB and used to initialize the household loads in Simulink.

The proposed phase allocation distributes household loads more evenly among the three phases based on their assumed loading. This provides a basis for investigating the potential improvement in phase balance through household re-phasing.

## 5. MATLAB and Simulink Implementation

The implementation is organized into the following main files:

### MATLAB scripts

- `init_params.m` – Initializes transformer, source, feeder, and system parameters.
- `households.m` – Imports household data from Excel and prepares the load parameters and phase-allocation information.
- `household_results.m` – Processes simulation outputs, calculates electrical performance indicators, generates plots, and exports numerical results.

### Simulink models

- `lv_feeder_unbalanced.slx` – Represents the initial unbalanced household loading arrangement.
- `lv_feeder_balanced.slx` – Intended to represent the proposed balanced household phase arrangement.

The models use voltage and current measurements to evaluate the operating condition of the distribution feeder.

## 6. Measurements and Result Analysis

The simulation results are processed using MATLAB. The following quantities are considered:

- Three-phase transformer voltage.
- Three-phase transformer current.
- Neutral current.
- Active and reactive power.
- Household current distribution.
- Phase-wise current and apparent power.
- Current imbalance.
- Voltage at the final pole.
- Voltage drop between the transformer and final pole.

The result-processing script generates the following plots:

1. Household current distribution.
2. Phase-wise current distribution.
3. Phase-wise apparent power.
4. Phase current deviation from the average.

Additional numerical indicators are included in the simulation summary.

### Preliminary Unbalanced Case Results

The following values were recorded from an initial unbalanced simulation:

| Parameter | Phase A | Phase B | Phase C |
|---|---:|---:|---:|
| Transformer voltage (V) | 321.0676 | 319.5265 | 321.0918 |
| Transformer current (A) | 49.3217 | 63.0208 | 48.7757 |

Other recorded quantities:

- Neutral current: 13.6385 A
- Active power: 23,266.08 W
- Reactive power: 11,189.16 var

**Note:** The voltage and current measurement conventions (peak or RMS) must be verified before using these values for final engineering comparisons. These are preliminary simulation results, not field measurements.

## 7. Limitations and Current Status

- Household consumption data is synthetic and requires validation using actual load data.
- The proposed phase allocation is based on assumed household loading.
- The balanced arrangement requires verification through the corresponding physical electrical connections and simulation.
- Feeder conductor parameters are currently based on common assumed values and can be made span-specific.
- Further validation of voltage drop, current imbalance, and other performance indicators is required.

## 8. Future Work

The following improvements are planned:

### 8.1 Excel-Based Feeder Parameter Allocation

Extend the Excel workbook to include individual line resistance and reactance parameters for each feeder span. These parameters will be imported into MATLAB and assigned to the corresponding Simulink line sections.

### 8.2 Automated Household Phase Allocation

Develop an algorithm that recommends the phase connection of each household based on its active and reactive power demand.

Initially, this can be implemented using a load-balancing or optimization algorithm. In a later stage, an Artificial Neural Network (ANN) may be investigated for automated phase allocation, subject to the availability of a suitable dataset.

### 8.3 Further Simulation and Validation

- Complete and verify the balanced feeder simulation.
- Compare unbalanced and balanced operating conditions.
- Evaluate improvements in phase current distribution, neutral current, and voltage profile.
- Investigate the effect of different household loading conditions.

### 8.4 Hardware Implementation

The longer-term objective is to investigate the practical implementation of phase balancing using measurement devices, switching arrangements, and a microcontroller-based control system.

## 9. Repository Structure

```text
LV-Distribution-Feeder-Model/
│
├── README.md
│
├── MATLAB/
│   ├── init_params.m
│   ├── households.m
│   └── household_results.m
│
├── Simulink/
│   ├── lv_feeder_unbalanced.slx
│   └── lv_feeder_balanced.slx
│
├── Data/
│   └── household_data.xlsx
│
├── Results/
│   ├── household_current.png
│   ├── phase_current.png
│   ├── phase_kVA.png
│   ├── current_imbalance.png
│   └── summary.txt
│
└── Documentation/
    └── Week_3_Progress_Report.pdf
```

*The structure above is suggested; files should be included as they become available and verified.*

## 10. Reproducing the Simulation

1. Clone or download this repository.
2. Open MATLAB and set the project directory as the current working directory.
3. Ensure MATLAB/Simulink and the required toolboxes are installed.
4. Run `init_params.m` to initialize the system parameters.
5. Run `households.m` to import and prepare the household load data.
6. Open the required Simulink model.
7. Run the simulation.
8. Execute `household_results.m` to process and export the results.

Check that the Excel workbook and all MATLAB scripts are located in their expected directories before running the simulation.

---

**Project Note:** This repository documents the ongoing development of the distribution feeder model. Models, datasets, results, and control strategies may be updated as the project progresses.