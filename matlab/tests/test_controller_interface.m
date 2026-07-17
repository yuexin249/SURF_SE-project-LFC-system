%% Basic interface test for controller skeleton
% Run this file from MATLAB. It checks dimensions and basic finite outputs.

clear; clc;

addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'controller'));

ctrl_param = init_controller_params(1);
ctrl_state = init_controller_state(ctrl_param);

x_event = [0.02; 0.01; -0.03; 0.04];
[u, ctrl_state, debug] = smc_controller(x_event, ctrl_state, ctrl_param);

assert(isscalar(u), 'u must be scalar for each area.');
assert(isfinite(u), 'u must be finite.');
assert(isscalar(debug.s), 's must be scalar for the current SISO area controller.');
assert(isfinite(debug.s), 's must be finite.');
assert(isfield(ctrl_state, 'b'), 'ctrl_state must keep integral memory b.');

disp('Controller interface test passed.');

