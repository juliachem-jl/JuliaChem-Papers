#!/bin/bash
#COBALT -n 1
#COBALT -t 6:00:00
#COBALT -O /home/ac.jhayes/source/JuliaChem.jl/JuliaChem-Papers/DF-RHF-Benchmark/SingleNode_JLSE_S22_RHF_vs_ScreenedDF/S22_16_19
#COBALT -q skylake_8180

cd /home/ac.jhayes/source/JuliaChem.jl/JuliaChem-Papers/DF-RHF-Benchmark/SingleNode_JLSE_S22_RHF_vs_ScreenedDF/

module use /soft/modulefiles
module load cmake
module load intel/oneapi
export CC=/soft/packaging/spack-pe-gcc-0.6.1/builds/linux-opensuse15-x86_64/gcc-11.4.0/gcc-11.4.0-da7oqyh55pn77nizkk35hbje6xv5i7op/bin/gcc
export CXX=/soft/packaging/spack-pe-gcc-0.6.1/builds/linux-opensuse15-x86_64/gcc-11.4.0/gcc-11.4.0-da7oqyh55pn77nizkk35hbje6xv5i7op/bin/gcc

export PATH="/home/ac.jhayes/languages/julia-1.10.3/bin/:$PATH"

script=/home/ac.jhayes/source/JuliaChem.jl/JuliaChem-Papers/DF-RHF-Benchmark/SingleNode_JLSE_S22_RHF_vs_ScreenedDF/density-fitting-vs-rhf.jl

julia --threads=56 --check-bounds=no --math-mode=fast --optimize=3 --inline=yes --compiled-modules=yes $script 16 3
