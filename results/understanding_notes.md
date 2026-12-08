# Understanding notes: how the truss project works, in plain words

These notes walk through every stage in everyday language: what it does, why it was done that way, what the key numbers mean, and questions an examiner is likely to ask. Numbers are rounded; the exact values are in `results_log.md`.

---

## 0. The problem in one paragraph

We have a frame of 10 steel-like bars (a truss) fixed to a wall at the left. Heavy loads pull two joints down and light loads push two joints up. We choose how thick each bar is (its cross-section area, between 0.05 and 35 square inches). Thicker bars are stronger and stiffer but heavier. The goal is the **lightest truss** where **no bar is over-stressed** (25 000 psi) and **no joint moves more than 2 inches**.

* Decision variables: the 10 areas.
* Objective: weight = density × sum of (area × length). This is a simple sum, so we always calculate it exactly.
* Constraints: 10 stress limits, 8 displacement limits, and the area bounds.

Our UB digits 0047 give A = 1.0 and B = 1.0, so the loads are 100 000 lb down and 10 000 lb up. C and D are not used anywhere in the brief.

**The answer:** about **4 448 lb**, with bars 2, 5 and 10 at the minimum size (they hardly carry load) and bars 1 and 3 the thickest. Both the displacement limit and some stress limits are "active" (exactly at their limit), which is typical: the optimum leans against the constraints.

---

## 1. FEA model (`src/fea_full.m`)

**What it does.** Works out how much each joint moves and how much stress is in each bar for a given set of areas.

**How, in simple steps.**
1. Each bar acts like a spring. Its stiffness is E × A / L (stiffer if thick, short, or made of stiff material).
2. We add all the bar springs into one big table (the global stiffness matrix K) that links forces at the joints to movements at the joints.
3. The two wall joints cannot move, so we delete their rows and columns.
4. Solve K × u = F for the movements u.
5. Stress in a bar = E × (change in length / original length).

**Why trust it.** It matches an independent solver to 4 significant figures (test `tests/test_fea.m`), and when we use the classic textbook version of this problem it reproduces the published answer.

**Lecture code bug we found.** The supplied `fea.m` gives "maximum strain" in the place where it says "maximum displacement". Strain is about 0.02, displacement is about 35 inches, so with the lecture file the displacement limit would never be noticed. We kept the original untouched and wrote `fea_fixed.m`.

**Viva questions.**
* *Why remove rows and columns for the supports?* Those movements are known (zero), so they are not unknowns; removing them makes K solvable (otherwise the whole truss could slide away and K would be singular).
* *Is the truss statically determinate?* No. 10 bars, 8 free movements: 2 more bars than needed, so it is indeterminate to degree 2. That means forces depend a little on the areas, which matters for the regression.
* *Why is weight linear?* Weight = density × Σ A × L, a plain weighted sum of the areas.

---

## 2. Design of experiments (`src/lhs_sample.m`, `src/collect_data.m`)

**What it does.** Chooses which designs to run through the FEA so that we can build a cheap approximation (a "surrogate") of the stresses and displacements.

**Why not the lecture full factorial grid?** A grid with 5 levels per bar needs 5¹⁰ ≈ **9.8 million** runs. Far too many, and most combinations would be pointless.

**Latin hypercube (LHS), in plain words.** Cut each bar's range into 300 equal slices. Make sure every slice is used exactly once for every bar, and shuffle which slices go together. You get 300 designs that cover the whole range of every bar evenly, with no clumps.

**Why sample on a log scale?** Areas go from 0.05 to 35, a factor of 700. On an ordinary scale, almost no points would land below 1 in², yet that is exactly where stresses change fastest and where several optimal bars end up. On a log scale, each "factor of 10" gets the same number of points.

**Validation set.** A second, separate set of 100 points (different random seed) that is never used to fit the models. It tells us honestly how well the models predict new designs.

**Viva questions.**
* *Why 300 points?* The quadratic model has 66 unknown coefficients; 300 points give plenty of spare data (234 degrees of freedom) to estimate them reliably.
* *Why seed the random numbers?* So anyone re-running the code gets exactly the same points and results.

---

## 3. Regression models (`src/fit_models.m`, lecture `myfit.m`)

**What it does.** Fits a polynomial formula to each of the 18 responses (10 stresses, 8 displacements) so the optimiser can predict them instantly.

**The key idea: use 1/A, not A.** Stress = force ÷ area. If the force stayed fixed, stress would be exactly a straight line in 1/A. Our truss redistributes force a little as areas change, so it is *nearly* linear in 1/A, and a quadratic in 1/A captures the rest. A polynomial in A tries to bend a curve shaped like 1/A over a factor of 700 and fails badly.

**What the numbers say (validation R², closer to 1 is better):**

| Model | Validation R² (average) | Meaning |
|---|---|---|
| quadratic in 1/A | about 0.92 | good: explains about 92% of the variation in new data |
| linear in 1/A | about 0.68 | too simple |
| quadratic in A | about 0.1 | useless, and worse on new data than on training data (overfitting) |
| linear in A | about 0.18 | useless |

* **R²**: fraction of the variation the model explains (1 = perfect).
* **Adjusted R²**: R² with a penalty for using many terms, so adding useless terms does not look like an improvement.
* **Validation R² and RMSE**: the same checks on data the model never saw. RMSE is the typical size of the error in psi or inches. This is the honest test.

**Why not fit "maximum stress" directly?** The maximum jumps from one bar to another as the design changes, which puts sharp corners in the response. Polynomials are smooth and cannot follow sharp corners. Modelling each bar separately and checking all 10 keeps every response smooth.

**Sanity check.** Weight is exactly linear in A, so a linear model in A fits it with R² = 1.000000. That proves the fitting code itself works.

**Changes to the lecture `myfit.m`** (copy in `src/myfit_fixed.m`): it now returns the coefficients (the original only printed them), uses full-precision numbers instead of rounded printed ones, and corrects the adjusted R² and RMSE formulas.

**Viva questions.**
* *R² is 0.92, so why did the first optimum fail?* See section 6. A model can be good on average and still wrong exactly where it matters.
* *Why order 2 and not 3?* Order 3 in 10 variables has 286 terms; with 300 points there would be almost nothing left to estimate the error, and it would overfit.

---

## 4. Our own 1D method: parabolic interpolation (`src/parabolic.m`)

**What a 1D method is for.** Many nD optimisers repeatedly pick a direction and then ask "how far should I go along this line?" The 1D method answers that question.

**How ours works, in plain words.**
1. Use the lecture `interval.m` to find a stretch [a, b] that contains the lowest point.
2. Pick a third point c inside. Draw the parabola (U-shaped curve) through the three points.
3. Jump to the bottom of the parabola. Keep the best three points and repeat.
4. Near a minimum, smooth functions look like parabolas, so this homes in very fast (much faster than cutting the interval by a fixed fraction, as golden section does).

**Safety nets (and why each was needed).**
* If the parabola is upside down or its bottom is outside [a, b], take a golden section step instead.
* If a parabolic step shrinks the interval less than a golden step would, the next step is golden. This was needed because the penalty function has a *kink* (it is flat-ish until a limit is crossed and then rises steeply); pure parabolic steps crawled along one side.
* Never return a point worse than where the line started. Without this, starting exactly on a kink made the method step to a worse point, and steepest descent then ran off to absurd areas.

**Results.** On the lecture test function x² − 4x + 5, parabolic finds x = 2 exactly with about half the calls of golden section. On a real line from the truss problem it is the most accurate method and needs fewer calls than golden section. The lecture `halfinterval` stops at the wrong place on the truss line because it compares the two end values rather than values near the middle.

**Viva questions.**
* *Why does parabolic beat golden section?* Golden section only uses "which is lower", throwing away the actual values. The parabola uses the values themselves, so it can jump close to the minimum in one go.
* *When can it fail?* On kinks or flat regions, where a parabola is a bad description. That is what the golden-step fallbacks are for.
* *Where are the function calls counted?* In the lecture `opt_obj.m`, through the global variable `num_called`.

---

## 5. The nD methods and the penalty function

**Penalty function (lecture `opt_obj.m`).** The lecture methods cannot handle constraints directly, so we add a "fine" for breaking a limit: penalised value = weight/1000 + 1000 × Σ (2 × violation)². No fine when everything is within limits. We made every constraint dimensionless (e.g. stress ÷ 25 000 − 1) so one fine weight suits them all. With weight 1000, being 1% over a limit costs as much as about 400 lb, so the optimiser takes limits seriously.

* *Sensitivity check:* a smaller fine (100) gives a slightly lighter but slightly unsafe answer (0.5% over). A bigger fine (10 000) gave a heavier answer that was still 1.2% over a stress limit: the fine became so steep that the optimiser stopped early, and the remaining error came from the model, not the penalty. A penalty answer always sits just outside the limits, because a tiny violation costs almost nothing.

**Methods compared.**
* **Steepest descent (`gradient.m`)**: go downhill, line search, repeat. It gets stuck zigzagging across the constraint boundary. Starting from all bars equal, its first step keeps all equal-length bars equal, so the 1D method makes no difference to its answer.
* **Powell (`src/powell.m`, written in lecture style)**: searches along each axis in turn, then along the overall move it just made, building up good search directions without derivatives. It uses our parabolic line search. We had to add a reset: when the directions "collapse" and a whole cycle gets nowhere, go back to the plain axes.
* **Hooke-Jeeves (`hj.m`)**: tries small steps up and down in each variable and halves the step when nothing helps. Simple and robust but uses many calls. Its first step is alpha × accuracy, so alpha was set to 1000 to start with a 1 in² step.
* **Simplex (`simplex.m`)**: lecture version of Nelder-Mead. Its reflection step is tiny (5 × accuracy), so it hardly moves and stops early.

**Built-in MATLAB solvers.** `fmincon` handles constraints exactly and uses gradients, so it reaches the true optimum with roughly ten times fewer evaluations than the penalty methods. `ga` (genetic algorithm) searches globally but needs many evaluations, so it is only run on the cheap surrogate, and only when the Global Optimization Toolbox is installed (it was not in the final MATLAB run). `fminsearch` is MATLAB's Nelder-Mead run on the same penalty function, a like-for-like comparison with the lecture methods. During development in Octave (which has no `fmincon`), `sqp` was used as a stand-in and is clearly labelled as such.

**Viva questions.**
* *Why does fmincon need fewer calls?* It uses slope information and treats the limits as limits, not fines.
* *Why are penalty answers slightly infeasible?* The fine grows with the square of the violation, so a tiny violation costs almost nothing while saving a little weight.
* *Why run from two starting points?* To check the answer does not depend on where you start (a sign of local minima or of a method stalling).

---

## 6. Why the first surrogate optimum failed, and the fix (adaptive refinement)

**What happened.** Most optimisers on the global model found designs of about 1 750 to 3 500 lb, which the model said were safe. The FEA showed they bend about three times too much (3 to 3.4 times the limit). The model's typical error (tens of thousands of psi) is small compared with the huge stresses in very thin bars (millions of psi), so R² looks good, but it is as large as the 25 000 psi limit itself. The optimiser looks for the lightest design the model believes is safe, so it is drawn straight to the places where the model is too optimistic.

**The fix: zoom in.** Around the current best design, draw a box (each area may go from 2/3 of its value to double), run 150 new FEA points inside it, fit a new local model on the points inside the box, optimise inside the box, check with the FEA, and repeat with a new box around the new answer. This is a "trust region": only trust the model where it has been fitted locally.

**Result.** Each round the design gets closer. After 3 rounds it is about 13% too heavy, because the box only lets each bar shrink by a factor of 1.5 per round, and some bars need to go from about 2 in² to 0.05 in². After 10 rounds it is within about 1% of the FEA optimum (4 490 lb against 4 448 lb), with every limit met. Stopping rule: the model's error at the answer is under 2% **and** no bar is being held back by the edge of the box.

**Viva questions.**
* *Is the surrogate worth it for this problem?* Honestly, not much: one FEA run takes about a millisecond, so optimising directly on the FEA is quick and exact. The surrogate route used 1 900 FEA runs, more than the 1 300 to 1 800 that `fmincon` needs directly on the FEA. Surrogates pay off when each analysis takes minutes or hours.
* *What would you improve?* Let the box grow when the answer hits its edge; model the bar forces instead of stresses (smoother); use a more flexible model such as Kriging.

---

## 7. How to run everything

* `run_all.m` regenerates every number, table, CSV and figure from scratch (a few minutes) and writes `results/results_log.md`.
* `tests/test_fea.m`, `tests/test_regression.m`, `tests/test_1d.m` check each stage.
* All problem data, including A and B from the UB number, are in `src/truss_config.m`; a different UB number is a two-line change.
