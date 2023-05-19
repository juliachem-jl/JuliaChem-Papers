#!/bin/bash

export JULIA_NUM_THREADS=111
export OMP_NUM_THREADS=111

# use without sysimg
export PATH="~/languages/julia-1.6.7/bin/:$PATH"

julia --check-bounds=no --math-mode=fast --optimize=3 --inline=yes --compiled-modules=yes ./density-fitting-vs-rhf.jl > ./s22_3_run_2.log
