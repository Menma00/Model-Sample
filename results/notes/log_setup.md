## 1. Assumptions and parameter values

| Item | Value | Reason |
|---|---|---|
| UB number digits a b c d | 0 0 4 7 | From the brief: A = 1 + 0.1a, B = 1 + 0.1b, C = 1 + c, D = 1 + d |
| A (load factor) | 1.0 | P1 = A x 10^5 lb = 100 000 lb, downward at nodes 2 and 4 |
| B (load factor) | 1.0 | P2 = B x 10^4 lb = 10 000 lb, upward at nodes 1 and 3 |
| C, D | 5, 8 | Not used anywhere in the brief, so not used |
| Young's modulus E | 10^7 psi (10^4 ksi) | Brief prints "105 ksi", a lost superscript; 10^4 ksi is the standard value for this benchmark truss. One parameter in `src/truss_config.m` |
| Density | 0.1 lb/in^3 | Brief |
| Allowable stress | 25 000 psi in tension and compression | Brief |
| Allowable displacement | 2 in, every free dof in x and y | Brief |
| Area bounds | 0.05 to 35 in^2 | Brief |
| Geometry | Nodes 1..6 at (720,360), (720,0), (360,360), (360,0), (0,360), (0,0) in; bays 360 in | Standard 10 bar truss; bars 1 to 6 are 360 in long, bars 7 to 10 are 360 x sqrt(2) in |
| Supports | Nodes 5 and 6 pinned (dofs 9 to 12 fixed) | Brief figure |
| Element | 2 node pin jointed bar, small displacement, linear elastic | Lecture FEA model |
| DoE sampling | Latin hypercube, uniform in log(A); 300 training, 100 validation points; seeds 0 and 1 | See section 3 |
| Regression variable | x = 1/A | Stress = force / area; see section 3 |
| Regression order | 2 (66 terms) | Order 1 too stiff; order 2 needs 66 coefficients, so 300 points give 234 error degrees of freedom |
| Penalty weights | wf = 1 on W/1000 lb, wg = 1000 on each normalised constraint, wh = 1 (H = 0) | Normalised constraints are comparable; wg = 1000 makes a 1% violation cost about 0.4 (400 lb), so violations dominate. Sensitivity in table 4.7 |
| Lecture option values | accuracy = 1e-3, alpha = 1000 (hj first step = 1 in^2), max = 200 iterations (gradient), 100 cycles (powell), 5000 (simplex) | hj starts with step alpha x accuracy; the default alpha = 1 gives a 0.001 in^2 step, far too small for areas in [0.05, 35] |
| Feasibility tolerance in verification | 1% over a limit | Exterior penalty answers always sit slightly outside the constraints |
| Adaptive refinement | 150 LHS points per round in a box x_c/1.5 .. x_c/0.5 in 1/A space (plus or minus 50% of x = 1/A), up to 10 rounds | See section 3 and the discussion |
| Random seeds | `set_seed(0)` training, `set_seed(1)` validation, `set_seed(2)` refinement, `set_seed(0)` before every optimiser run | Reproducible. MATLAB and Octave give different random streams for the same seed, so sample points differ between them |

## 2. Optimisation problem

Decision variables: bar areas A = (A_1, ..., A_10), in^2.

Minimise the weight

    W(A) = rho * sum_{i=1..10} A_i L_i        (lb)

subject to

    g_i(A)      = |sigma_i(A)| / 25000 - 1 <= 0      i = 1..10   (stress, tension and compression)
    g_{10+j}(A) = |u_j(A)| / 2 - 1 <= 0              j = 1..8    (x and y displacement of nodes 1 to 4)
    0.05 <= A_i <= 35                                i = 1..10

where sigma_i(A) and u_j(A) come from the FEA model (or its regression surrogate). For the lecture penalty methods the bounds are written as normalised constraints (0.05 - A_i)/0.05 <= 0 and A_i/35 - 1 <= 0, giving 38 inequality constraints G, and the objective is scaled as F = W/1000. The lecture penalty function (`opt_obj.m`) is

    P(A) = wf * F + sum_k wg * (G_k + |G_k|)^2

which is zero penalty when every G_k <= 0 and 4 wg G_k^2 for a violated constraint.

Weight is exactly linear in A, so the objective is always evaluated exactly; only the 18 constraint responses use regression models.

## 3. Method choices

* **FEA.** Direct stiffness method, global stiffness assembled from 2D bar elements, supports applied by removing the fixed dofs, member stress sigma = (E/L) [-c -s c s] u_e. `src/fea_full.m` returns every stress and displacement (the regression needs them all); `src/fea_fixed.m` keeps the lecture signature `[W,S,D] = fea(Truss,nShow)`.
* **Why not a full factorial DoE.** The lecture DoE (`fea_main.m` / `fea_even`) is a full grid. With 10 variables and 5 levels it needs 5^10 = 9 765 625 FEA runs, and a 2 level grid would only fit linear effects. A Latin hypercube spreads any number of points so every variable is sampled evenly over its whole range; 300 points are enough for the 66 term quadratic.
* **Log uniform sampling.** Areas span almost three decades (0.05 to 35). Uniform sampling in A would put about 1 point in 700 below 0.1 in^2, yet stresses change fastest there and the optimum has several bars at the lower bound. Sampling log(A) uniformly gives each decade the same number of points.
* **Regression in 1/A.** Member stress is axial force divided by area. In a statically determinate truss the forces do not depend on the areas, so sigma_i = N_i / A_i is exactly linear in 1/A_i. This truss is indeterminate to degree 2 (10 bars, 8 free dofs), so forces redistribute a little with the areas, and displacements (sum of N n L /(E A) terms) are also close to linear in 1/A. A polynomial in A cannot represent a 1/A shape over three decades.
* **No regression on max stress or max displacement.** The maximum switches between bars as the design changes, which puts kinks in the response that a smooth polynomial cannot fit; each bar stress and each displacement is modelled separately (18 models) and the constraints are applied to each.
* **Validation.** Training R^2 always rises as terms are added; adjusted R^2 corrects for the number of terms; an independent validation set (different seed, never used in fitting) gives the honest prediction error.
* **Adaptive refinement.** The global model has to fit stresses from about 10^3 to more than 10^6 psi, so near the optimum (stresses at 25 000 psi) its absolute error is large compared with the limit. Each round fits a local quadratic (in 1/A) to the points inside a box around the current optimum and optimises it inside that box (a trust region). The box is plus or minus 50% of x = 1/A, i.e. A from A_c/1.5 to 2A_c, clipped to the bounds. Stopping rule: surrogate constraint error at the optimum below 2% (largest difference between predicted and FEA normalised constraints) and no bar held by a box edge.
* **Own 1D method: parabolic interpolation.** Brackets with the lecture `interval.m`, then fits a parabola through three bracketing points and moves to its vertex; falls back to a golden section step when the parabola is not cup shaped, its vertex leaves the bracket, or the last parabolic step shrank the bracket less than a golden step would (protects against slow one sided convergence at kinks such as a penalty switching on). If the vertex almost coincides with the current best point it is moved by half the accuracy so the bracket keeps shrinking. Stops when the bracket is smaller than the accuracy, and never returns a point worse than the start of the line.

## 3a. Code inventory

**Lecture code reused unchanged (in `lecture/`, called directly):** `opt_obj.m`, `opt_init_option.m`, `opt_out_middle.m`, `interval.m`, `getGradient.m`, `golden.m`, `halfinterval.m`, `newton1.m`, `gradient.m`, `hj.m`, `simplex.m`, `fun1.m`; `myfit.m` (run in `tests/test_regression.m` for comparison).

**Lecture code not used:** `fea.m` (bug, replaced by `src/fea_fixed.m`), `fea_data.m` (broken: uses undefined `AH` and `Truss`), `fea_main.m` (needs the missing `fea_even.m`), `main.m` (needs the missing `opt.m`, `newton.m`), `myfit_main.m`, `fun2.m`, `func1.m`, `funm1.m` (examples).

**Lecture code fixed (copy in `src/` with `_fixed` suffix, original untouched):**

| File | Problem in the supplied file | Fix |
|---|---|---|
| `fea.m` -> `src/fea_fixed.m` | Third output `MaxDisp` is the largest absolute bar strain, not the largest nodal displacement (at all A = 1 it returns 0.0185 instead of 35.6 in) | Returns max absolute nodal displacement; weight and max stress identical to the lecture version (checked in `tests/test_fea.m`) |
| `myfit.m` -> `src/myfit_fixed.m` | Returns nothing (models only printed); predictions rebuilt from coefficients rounded to `option.decimal` digits via `eval`; adjusted R^2 uses n - p instead of n - p - 1; the value printed as RMSE is the sum of squared errors; calls `append`, `strlength`, `table` (not in Octave) | Returns coefficients, term exponents, fitted values and statistics; full precision predictions; corrected adjusted R^2 and RMSE; printing optional. Term generation (`fit_items`) and the least squares solve are unchanged |

**New code (`src/`):** `truss_config.m` (all problem data), `fea_full.m`, `fea_fixed.m`, `lhs_sample.m`, `collect_data.m`, `fit_models.m`, `area_to_x.m`, `predict_model.m`, `validate_model.m`, `parabolic.m` (own 1D method), `powell.m` (Powell conjugate directions with a reset to the coordinate axes when a cycle stalls; missing from the lecture set), `truss_surrogate.m`, `truss_direct.m`, `truss_constraints.m`, `truss_weight.m`, `verify_design.m`, `adaptive_refine.m`, `run_lecture_methods.m`, `run_builtin.m`, `run_1d_benchmark.m`, `truss_line_problem.m`, `penalty_value.m`, `tracked_fun.m`, `track_start.m`, `track_stop.m`, `make_result.m`, `stage_modelling.m`, `stage_1d.m`, `stage_optimisation.m`, `make_figures.m`, `draw_truss.m`, `write_results_log.m`, and small helpers (`setup_paths.m`, `set_seed.m`, `write_csv.m`, `output_names.m`, `new_figure.m`, `save_figure.m`, `print_1d_table.m`). `compat/` holds Octave only shims (`append`, `strlength`, `table`), added to the path only under Octave. Tests: `tests/test_fea.m`, `tests/test_regression.m`, `tests/test_1d.m`.

**Built in solvers.** `fmincon` (sqp, interior-point) needs the Optimization Toolbox and `ga` the Global Optimization Toolbox; each call is guarded and skipped with a printed note when the toolbox is missing. `fminsearch` is base MATLAB and runs everywhere on the same penalty function as the lecture methods. Under Octave only, `sqp` is run as a stand in and labelled "sqp (Octave substitute, not fmincon)"; its output is never reported as fmincon.
