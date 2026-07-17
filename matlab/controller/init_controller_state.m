function ctrl_state = init_controller_state(ctrl_param)
%INIT_CONTROLLER_STATE Initialize controller internal memory.
%
%   The discrete integral sliding-mode controller needs a memory term b_i(k).
%   This state struct keeps that term and debugging history isolated from the
%   power-system model.

    ctrl_state.b = 0;
    ctrl_state.s = 0;
    ctrl_state.last_u = 0;
    ctrl_state.last_x_event = ctrl_param.x0;
    ctrl_state.step = 0;
end

