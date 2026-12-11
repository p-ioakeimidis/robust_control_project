# Robust Control of a Floating Wind Turbine

**TU Delft · MSc Systems and Control · SC42145 Robust Control**

We designed three controllers for a **1.8 MW floating wind turbine** and tested them in MATLAB. The goal was to restore rated generator speed after a sudden increase in wind speed while limiting tower motion and actuator effort.

As part of a three-person team, I analysed the linearised turbine model, tuned the pitch-only PI baseline, designed both multivariable controllers and checked stability and disturbance rejection in the time and frequency domains.

[Results](#results) · [Controller design](#controller-design) · [Stability checks](#stability-checks) · [Run the analysis](#run-the-analysis)

## Results

For a **+1 m/s wind step** at the **14 m/s** operating point, the fixed-structure controller brought generator speed back within tolerance in **0.45 s**. The full-order H∞ controller took **3.70 s** and was the only multivariable design to meet the weighted performance target.

| Metric | Pitch-only PI | Full-order H∞ | Fixed-structure PI/P/P |
|---|---:|---:|---:|
| Controller states | 1 | 8 | 1 |
| Generator speed settling time | 56.31 s | 3.70 s | **0.45 s** |
| Peak absolute speed deviation | 0.2093 rad/s | 0.04847 rad/s | **0.01653 rad/s** |
| First minimum in tower-top displacement | ≈ −0.35 m | −0.6308 m | −0.4133 m |
| Peak absolute torque deviation | 0 N·m | 11.49 N·m | 6.37 N·m |
| Weighted peak gain γ (target < 1) | — | **0.621** | 2.42 |
| Peak sensitivity Mₛ | — | **3.17** | 12.00 |

Generator speed has settled once it stays within **±0.01 rad/s** of its rated value of **180 rad/s**. Tower motion continues after speed settles. The pitch-only baseline holds torque constant. Dashes indicate metrics outside the baseline comparison.

### Choosing a controller

Compared with full-order H∞, the fixed-structure design reduced speed settling time by **88%** and peak torque deviation by **45%** in this test. Its peak sensitivity near 0.2 rad/s was **3.8 times as large**. This peak measures amplification for the worst combination of output disturbances at that frequency.

We favoured the **fixed-structure controller** for its simplicity and wind-step response. The **full-order controller** is the better choice when the weighted gain limit is mandatory. The simulations establish nominal performance. Robustness to plant uncertainty requires further testing.

## Controller design

### SISO baseline with blade-pitch control

The transfer function from blade pitch to generator speed has two right-half-plane zeros near 0.2 rad/s. Increasing the proportional gain from 6 to 8 reduced the gain margin from 2.12 to 1.74, below our target of 2. We retained `K(s) = 6 + 0.7/s`, with a first gain crossover of 0.183 rad/s.

### Full-order MIMO H∞

I used the relative gain array to assess how blade pitch and generator torque affect speed and tower displacement. The two-input, two-output plant has no right-half-plane transmission zeros. This gave us more freedom to coordinate both actuators.

I used `hinfsyn` to minimise the worst-case gain from output disturbances to weighted errors and control inputs. The mixed-sensitivity weights penalised low-frequency speed error and sustained torque changes. Torque helped during the transient while pitch provided the steady correction.

### Fixed-structure MIMO H∞

The first one-state MIMO design used only speed feedback, and the tower oscillations decayed slowly. We added proportional feedback from tower displacement to blade pitch and retuned the four gains using `hinfstruct`. This lowered γ from **8.57 to 2.42** while retaining a single integrator.

In the final PI/P/P controller, speed error drives blade pitch through a PI term and generator torque through a proportional term. Tower displacement also adjusts blade pitch through the fourth gain.

## Stability checks

I checked the full-order interconnection using the [generalised Nyquist plot](MS7_Nyquist_Improved.png) and the eigenvalues of the complete plant–controller state matrix. Both checks indicated internal stability. The rightmost closed-loop pole had a real part of **−0.01057 s⁻¹**.

The [full-order wind response](MS8_MIMO_Only.png) shows speed, tower displacement, pitch and torque. I also compared the singular values of sensitivity and complementary sensitivity across frequency to identify where the controllers amplified disturbances and measurement noise.

<details>
<summary>View the full-order wind response and generalised Nyquist plot</summary>

![Full-order wind-step response showing speed, tower displacement, blade pitch and torque](MS8_MIMO_Only.png)

![Generalised Nyquist plot of the return difference determinant and a close-up around the origin](MS7_Nyquist_Improved.png)

</details>

## Run the analysis

Requires **MATLAB**, **Control System Toolbox** and **Robust Control Toolbox**.

```bash
git clone https://github.com/p-ioakeimidis/robust_control_project.git
cd robust_control_project
```

Set the repository root as the MATLAB current folder. Run the Live Scripts in order with the supplied [turbine model](Assignment_Data_SC42145_2026.mat) and [wind simulation helper](simWind.m) on the path.

| Step | Live Script | Analysis |
|---|---|---|
| 1 | [`part_1_a.mlx`](part_1_a.mlx) | Plant dynamics, PI tuning and stability margins |
| 2 | [`part_1_b.mlx`](part_1_b.mlx) | Generalised plant, H∞ synthesis and wind-step comparison |
| 3 | [`part_1_C.mlx`](part_1_C.mlx) | Fixed-structure tuning and sensitivity analysis |

The [PI baseline](SISO_analysis.m) is also available as a MATLAB script. Part B saves the [generalised plant](MS5_GeneralizedPlant.mat) and [full-order controller](MS7_Results.mat) used in Part C. Fixed-structure tuning uses random starting points, so optimised gains may vary between runs.

## Project team

[Panagiotis Ioakeimidis](https://github.com/p-ioakeimidis), Nick Grigoriadis and Christos Papathanasiou · Group 21, Delft Center for Systems and Control.

The course supplied the state-space model. Simulation results come from Tables 5–7 of our report, *Control Design for a Floating Wind Turbine*.

[MIT License](LICENSE)
