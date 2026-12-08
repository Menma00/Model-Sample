function set_seed(seed)
% SET_SEED  Seed the random number generator so runs are reproducible.
% Uses rng where it exists (MATLAB, Octave 7+), otherwise the older
% rand('seed') form. Note MATLAB and Octave give different random
% streams for the same seed, so sample points differ between the two.
if exist('rng') > 0
    rng(seed, 'twister');
else
    rand('twister', seed);
end
end
