#!/bin/bash
#SBATCH -A m4265
#SBATCH -C cpu
#SBATCH -q regular
#SBATCH -t 6:00:00
#SBATCH -N 1
#SBATCH --ntasks-per-node=1
#SBATCH -c 128
#SBATCH -J s22_3_19
#SBATCH -o /global/homes/j/jhayes1/source/JuliaChem.jl/JuliaChem-Papers/DF-RHF-Benchmark/SingleNode_S22_3_Perlmutter/s22_3_19.out

script=/global/homes/j/jhayes1/source/JuliaChem.jl/JuliaChem-Papers/DF-RHF-Benchmark/SingleNode_S22_3_Perlmutter/density-fitting-vs-rhf.jl
export PATH="/global/homes/j/jhayes1/software/julia-1.9.3/bin:$PATH"

module load PrgEnv-gnu
module load cudatoolkit
export MPICH_GPU_SUPPORT_ENABLED=0 # cuda aware mpi not needed
# export CRAY_ACCEL_TARGET=nvidia80 #include if using GPU

export JULIA_NUM_THREADS=128
export BLIS_NUM_THREADS=64
export OPENBLAS_NUM_THREADS=64

srun --cpu-bind=socket  julia --check-bounds=no --math-mode=fast --optimize=3 --inline=yes --compiled-modules=yes $script 19 6
