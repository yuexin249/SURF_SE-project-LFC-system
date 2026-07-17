# SURF_SE-project-LFC-system

## Controller Group Week 2 Skeleton

The controller-group Week 2 MATLAB skeleton is under:

```text
matlab/controller/
matlab/examples/
matlab/tests/
docs/controller_interface_week2.md
```

Main controller interface:

```matlab
[u, ctrl_state, debug] = smc_controller(x_event, ctrl_state, ctrl_param)
```

This is an interface skeleton only. The placeholder matrices `K_i`, `L_i`,
`E_i`, and related reaching-law parameters should be replaced after the model
matrices and LMI/controller design are finalized.
