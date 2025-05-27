#!/bin/bash
#SBATCH -A m4265
#SBATCH -C cpu
#SBATCH -q regular
#SBATCH -t 24:00:00
#SBATCH -N 1
#SBATCH --ntasks-per-node=2
#SBATCH --cpus-per-task=64
#SBATCH -J S22_3_compile
#SBATCH --hint=nomultithread

# git checkout tags/0.4.4

module unload cudatoolkit
module load julia
module unload craype-accel-nvidia80
module load gcc

# export PATH=/pscratch/sd/j/jhayes1/software/julia-1.11.4/bin/:$PATH

export CRAY_ACCEL_TARGET=nvidia80

export MPICH_GPU_SUPPORT_ENABLED=0

export JC_path=/pscratch/sd/j/jhayes1/source/JuliaChem.jl

export script_path=$JC_path/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/0.4.4/S22_3_compile/perlmutter
cd $script_path
export input_file_path=$JC_path/JuliaChem-Papers/DF-RHF-Paper/Inputs/S22_3
echo $input_file_path
export cpu_getter_script=$JC_path/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/Scripts/run_with_cpu_test.jl

export j_project_path=/pscratch/sd/j/jhayes1/source/JuliaChem.jl/perlmutter_gpu_env_10_4

# export sysimg_path=/pscratch/sd/j/jhayes1/source/JuliaChem.jl/JuliaChem_sysimg.so

export threads_per_socket=64


export OPENBLAS_NUM_THREADS=$threads_per_socket

export JULIA_NUM_THREADS=$threads_per_socket

export compile_script=/pscratch/sd/j/jhayes1/source/JuliaChem.jl/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/0.4.4/S22_3_compile/perlmutter/compile.jl
julia --project=$j_project_path --threads=$threads_per_socket --check-bounds=no --math-mode=fast --optimize=3 --inline=yes --compiled-modules=yes $compile_script  &> ./compile.log 
