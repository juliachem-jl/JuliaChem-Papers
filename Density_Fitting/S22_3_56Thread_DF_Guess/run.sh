#!/bin/bash

export JULIA_NUM_THREADS=56
export OMP_NUM_THREADS=56

# use without sysimg
export PATH="~/languages/julia-1.9.1/bin/:$PATH"

cd /home/ac.jhayes/source/JuliaChem.jl/JuliaChem-Papers/Density_Fitting/S22_3_56Thread_DF_Guess

julia --check-bounds=no --math-mode=fast --optimize=3 --inline=yes --compiled-modules=yes ./density-fitting-vs-rhf.jl > ./results/s22_3_DF_GUESS_run_secondset.log
