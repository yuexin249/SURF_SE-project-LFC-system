function [u, ctrl_state, debug] = smc_controller(x_event, ctrl_state, ctrl_param)
%SMC_CONTROLLER Event-triggered discrete integral SMC controller skeleton.
%
%   [u, ctrl_state, debug] = SMC_CONTROLLER(x_event, ctrl_state, ctrl_param)
%   computes one control input for one area.
%
%   Inputs
%   ------
%   x_event    : latest event-triggered state x_i(k_l), 4-by-1
%   ctrl_state : controller memory, including b_i(k)
%   ctrl_param : controller parameters, including K_i, L_i, Omega, rho
%
%   Outputs
%   -------
%   u          : scalar control input u_i(k)
%   ctrl_state : updated controller state
%   debug      : intermediate values for plotting and debugging

    s = compute_sliding_surface(x_event, ctrl_state, ctrl_param);
    sat_s = sat_function(s, ctrl_param.boundary);

    feedback_term = ctrl_param.K * x_event;
    reaching_term = -ctrl_param.Omega * s;
    robust_term = ctrl_param.rho * sat_s;

    u = feedback_term + reaching_term + robust_term;

    ctrl_state.s = s;
    ctrl_state.last_u = u;
    ctrl_state.last_x_event = x_event;
    ctrl_state.step = ctrl_state.step + 1;

    % Update b_i(k) after computing u. If the team chooses a different
    % timing convention, only this line needs to move in the simulation loop.
    ctrl_state = update_integral_term(ctrl_state, x_event, ctrl_param);

    debug = struct();
    debug.s = s;
    debug.sat_s = sat_s;
    debug.feedback_term = feedback_term;
    debug.reaching_term = reaching_term;
    debug.robust_term = robust_term;
    debug.area_id = ctrl_param.area_id;
end

