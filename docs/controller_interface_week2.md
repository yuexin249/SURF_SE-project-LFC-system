# Controller Group Week 2 Interface Skeleton

This folder contains the Week 2 controller-group MATLAB skeleton for the
LFC paper reproduction project.

It is **not** the final controller implementation. The purpose is to freeze
the controller interface before the modeling, network, and simulation modules
are integrated in Week 3.

## Controller Responsibility

For each control area:

```text
input : x_i(k_l), the latest event-triggered state
output: u_i(k), the LFC control input
goal  : drive Delta f_i and Delta P_tie-i back to zero
```

State order:

```text
x_i = [Delta f_i; Delta P_tie_i; Delta P_m_i; Delta P_g_i]
```

## MATLAB Files

```text
matlab/controller/init_controller_params.m
matlab/controller/init_controller_state.m
matlab/controller/sat_function.m
matlab/controller/compute_sliding_surface.m
matlab/controller/update_integral_term.m
matlab/controller/smc_controller.m
matlab/examples/run_controller_interface_demo.m
matlab/tests/test_controller_interface.m
```

## Main Function Interface

```matlab
[u, ctrl_state, debug] = smc_controller(x_event, ctrl_state, ctrl_param)
```

Inputs:

- `x_event`: latest event-triggered state `x_i(k_l)`, 4-by-1
- `ctrl_state`: controller memory, including integral term `b_i(k)`
- `ctrl_param`: controller parameters such as `K_i`, `L_i`, `Omega`, `rho`

Outputs:

- `u`: scalar control input for one area
- `ctrl_state`: updated controller memory
- `debug`: intermediate values such as `s_i(k)` and `sat(s_i(k))`

## Week 3 Replacement Points

The following values are placeholders and should be replaced after the paper
equations, model matrices, and LMI results are finalized:

- `K_i`
- `L_i`
- `E_i`
- `Omega`
- `rho`
- `boundary`

## Interface Dependencies

Modeling group should confirm:

- state order
- continuous matrices `A_i`, `B_i`, `F_i`, `C_i`
- discrete matrices `G_i`, `H_i`, `W_i`
- sampling period `Ts`

Network group should confirm:

- whether the controller receives `x_i(k)` or `x_i(k_l)`
- trigger flag format
- event-trigger threshold `epsilon_i`
- trigger weighting matrix `Phi_i`

Simulation group should confirm:

- whether areas are called separately or together
- how `u_i(k)` enters the LFC model
- which debug variables should be saved for plots

