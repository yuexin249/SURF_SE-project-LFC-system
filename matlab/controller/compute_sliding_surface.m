function s = compute_sliding_surface(x_event, ctrl_state, ctrl_param)
%COMPUTE_SLIDING_SURFACE Compute the discrete integral sliding variable.
%
%   s_i(k) = L_i*x_i(k_l) - L_i*x_i(0) + b_i(k)
%
%   x_event is the latest event-triggered state available to the controller,
%   i.e. x_i(k_l), not necessarily the current plant state x_i(k).

    validateattributes(x_event, {'double'}, {'column'});
    if numel(x_event) ~= ctrl_param.state_dim
        error('x_event must be a %d-by-1 column vector.', ctrl_param.state_dim);
    end

    s = ctrl_param.L * x_event - ctrl_param.L * ctrl_param.x0 + ctrl_state.b;
end

