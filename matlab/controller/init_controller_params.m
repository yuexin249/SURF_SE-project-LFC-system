function ctrl_param = init_controller_params(area_id)
%INIT_CONTROLLER_PARAMS Create placeholder controller parameters.
%
%   ctrl_param = INIT_CONTROLLER_PARAMS(area_id) returns a parameter struct
%   for one area. Values here are interface placeholders for Week 2. Replace
%   K, L, E, Omega, and rho after LMI/controller design is confirmed.

    if nargin < 1
        area_id = 1;
    end

    ctrl_param.area_id = area_id;

    % State order must stay consistent with the modeling group:
    % x_i = [Delta f_i; Delta P_tie_i; Delta P_m_i; Delta P_g_i]
    ctrl_param.state_dim = 4;
    ctrl_param.state_names = {'Delta_f', 'Delta_P_tie', 'Delta_P_m', 'Delta_P_g'};

    % Placeholder feedback and sliding-surface matrices.
    ctrl_param.K = [0.10, -0.18, 0.16, 0.02];
    ctrl_param.L = [1.00, 1.00, -0.25, 3.00];

    % Placeholder integral update matrix. Replace using E_i from the paper.
    ctrl_param.E = ctrl_param.L;

    % Reaching-law parameters.
    ctrl_param.Omega = 0.20;
    ctrl_param.rho = 0.05;
    ctrl_param.boundary = 1e-3;

    % Initial state used in the discrete integral sliding surface.
    ctrl_param.x0 = zeros(ctrl_param.state_dim, 1);
end

