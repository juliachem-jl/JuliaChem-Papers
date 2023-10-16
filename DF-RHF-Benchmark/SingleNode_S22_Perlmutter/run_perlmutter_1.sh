#!/bin/bash
#SBATCH -A m4265_g
#SBATCH -C gpu
#SBATCH -q regular
#SBATCH -t 6:00:00
#SBATCH -n 1
#SBATCH --ntasks-per-node=1
#SBATCH -c 128
#SBATCH -G 1
#SBATCH -J s22_1_5
#SBATCH -o /global/homes/j/jhayes1/source/JuliaChem.jl/JuliaChem-Papers/DF-RHF-Benchmark/SingleNode_S22_Perlmutter/results/s22_1_5.out


script=/global/homes/j/jhayes1/source/JuliaChem.jl/JuliaChem-Papers/DF-RHF-Benchmark/SingleNode_S22_Perlmutter/density-fitting-vs-rhf.jl
export PATH="/global/homes/j/jhayes1/software/julia-1.9.3/bin:$PATH"

module load PrgEnv-gnu
module load cudatoolkit
export MPICH_GPU_SUPPORT_ENABLED=0 # cuda aware mpi not needed
export CRAY_ACCEL_TARGET=nvidia80 #include if using GPU
echo $CRAY_ACCEL_TARGET
export JULIA_NUM_THREADS=128
export BLIS_NUM_THREADS=64
export OPENBLAS_NUM_THREADS=64

srun --cpu-bind=socket julia --check-bounds=no --math-mode=fast --optimize=3 --inline=yes --compiled-modules=yes $script 1 5

