function sat_value = sat_function(s, boundary)
%SAT_FUNCTION Paper-style saturation function for sliding-mode control.
%
%   sat_value = SAT_FUNCTION(s, boundary) returns the saturation term used
%   by the controller skeleton. This function follows the sign convention
%   used in the paper's reaching law:
%
%       sat(s) = -sign(s),      when |s| > boundary
%              = -s/boundary,   when |s| <= boundary
%
%   Inputs
%   ------
%   s        : sliding variable, scalar or vector
%   boundary : positive boundary-layer width
%
%   Output
%   ------
%   sat_value : saturated switching value with the same size as s

    if nargin < 2
        error('sat_function requires s and boundary.');
    end
    if boundary <= 0
        error('boundary must be positive.');
    end

    sat_value = -max(-1, min(1, s ./ boundary));
end

