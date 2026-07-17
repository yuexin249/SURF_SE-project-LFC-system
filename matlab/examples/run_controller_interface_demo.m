%% Controller interface demo for Week 2
% This demo does not reproduce the paper result yet. It only verifies that
% the controller-group interface can run before the modeling/network modules
% are integrated.

clear; clc;

addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'controller'));

ctrl_param = init_controller_params(1);
ctrl_state = init_controller_state(ctrl_param);

% Mock event-triggered states:
% x_i = [Delta f_i; Delta P_tie_i; Delta P_m_i; Delta P_g_i]
x_events = [
     0.020,  0.014,  0.010,  0.006;
     0.010,  0.007,  0.004,  0.002;
    -0.030, -0.020, -0.012, -0.006;
     0.040,  0.030,  0.020,  0.010
];

fprintf('k\\tu(k)\\ts(k)\\tsat(s)\\n');
for k = 1:size(x_events, 2)
    x_event = x_events(:, k);
    [u, ctrl_state, debug] = smc_controller(x_event, ctrl_state, ctrl_param);
    fprintf('%d\\t% .6f\\t% .6f\\t% .6f\\n', k, u, debug.s, debug.sat_s);
end

