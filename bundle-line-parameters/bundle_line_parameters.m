%% Bundled-Conductor Transmission Line Parameters (GMD, GMR, L, C)
% Computes per-unit-length inductance (H/m) and capacitance (F/m) of a
% transposed horizontal three-phase overhead transmission line with
% 2-, 3-, or 4-subconductor bundles.

clc;
clear;

% Interactive parameter input dialog
prompt = {'Adjacent phase spacing D (m):', ...
          'Number of subconductors per bundle (2, 3, or 4):', ...
          'Adjacent subconductor spacing d (m):', ...
          'Subconductor radius r (m):'};
dlgtitle = 'Parameters';
dims = [1 50];
definput = {'1', '4', '0.4', '0.05'};
answer = inputdlg(prompt, dlgtitle, dims, definput);

if isempty(answer)
    return;
end

D = str2double(answer{1});
n = str2double(answer{2});
d = str2double(answer{3});
r = str2double(answer{4});

% Effective self-GMR of a solid cylindrical subconductor (internal flux linkage)
r_prime = exp(-1/4) * r;

% Geometric Mean Distance (GMD) for horizontal phase spacing (D, D, 2D)
GMD = (D * D * 2 * D)^(1/3);

% Geometric Mean Radius for inductance (GMRL) and capacitance (GMRC)
switch n
    case 2
        GMRL = sqrt(r_prime * d);
        GMRC = sqrt(r * d);
    case 3
        GMRL = (r_prime * d^2)^(1/3);
        GMRC = (r * d^2)^(1/3);
    case 4
        GMRL = 1.09 * (r_prime * d^3)^(1/4);
        GMRC = 1.09 * (r * d^3)^(1/4);
    otherwise
        error('Number of bundle subconductors must be 2, 3, or 4.');
end

% Per-phase inductance (H/m)
L = 2e-7 * log(GMD / GMRL);

% Per-phase capacitance to neutral (F/m)
C = (2 * pi * 8.854e-12) / log(GMD / GMRC);

fprintf('GMD         = %.4f m\n', GMD);
fprintf('GMR_L       = %.4f m\n', GMRL);
fprintf('GMR_C       = %.4f m\n', GMRC);
fprintf('Inductance  = %.4e H/m\n', L);
fprintf('Capacitance = %.4e F/m\n', C);
