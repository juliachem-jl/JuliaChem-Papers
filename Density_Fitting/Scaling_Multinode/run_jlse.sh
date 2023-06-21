#!/bin/bash
num_threads=$1
script=$2
water_number=$3

module use /soft/modulefiles
module load cmake
module load gcc
module load openmpi/4.1.1-gcc

export CC=/soft/compilers/gcc/9.2.0/linux-rhel7-x86_64/bin/gcc
export CXX=/soft/compilers/gcc/9.2.0/linux-rhel7-x86_64/bin/gcc

export PATH="/home/ac.jhayes/languages/julia-1.9.1/bin/:$PATH"
export JULIA_NUM_THREADS=$num_threads

/home/ac.jhayes/source/JuliaChem.jl/mpiexecjl -n 2 julia --check-bounds=no --math-mode=fast --optimize=3 --inline=yes --compiled-modules=yes $script $water_number
