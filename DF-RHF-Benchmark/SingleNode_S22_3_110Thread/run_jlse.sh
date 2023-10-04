#!/bin/bash
#COBALT -n 1
#COBALT -t 1:00:00
#COBALT -O density_fitting
#COBALT -q skylake_8180

script=/home/ac.jhayes/source/JuliaChem.jl/JuliaChem-Papers/DF-RHF-Benchmark/SingleNode_S22_3_110Thread/density-fitting-vs-rhf.jl

module use /soft/modulefiles
module load openmpi/2.1.6-gcc

export PATH="/home/ac.jhayes/languages/julia-1.9.1/bin/:$PATH"
export JULIA_NUM_THREADS=55
export OPENBLAS_NUM_THREADS=55
 
 mpirun -x JULIA_NUM_THREADS -x OPENBLAS_NUM_THREADS -hostfile ${COBALT_NODEFILE} \
 -n 2 -N 2 /home/ac.jhayes/languages/julia-1.9.1/bin/julia \
 --check-bounds=no --math-mode=fast --optimize=3 --inline=yes --compiled-modules=yes $script 
