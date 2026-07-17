function ctrl_state = update_integral_term(ctrl_state, x_for_update, ctrl_param)
%UPDATE_INTEGRAL_TERM Update the integral memory b_i(k).
%
%   Week 2 interface version:
%       b_i(k+1) = b_i(k) - E_i*x_for_update
%
%   The exact E_i should be replaced after the paper equations and modeling
%   matrices are finalized.

    validateattributes(x_for_update, {'double'}, {'column'});
    if numel(x_for_update) ~= ctrl_param.state_dim
        error('x_for_update must be a %d-by-1 column vector.', ctrl_param.state_dim);
    end

    ctrl_state.b = ctrl_state.b - ctrl_param.E * x_for_update;
end

