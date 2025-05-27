#!/bin/bash
#SBATCH -A m4265
#SBATCH -C gpu
#SBATCH -q regular
#SBATCH -t 4:00:00
#SBATCH -N 1
#SBATCH --ntasks-per-node=1
#SBATCH --gpus-per-task=4
#SBATCH -c 128
#SBATCH -J polygliycine1
#SBATCH -o /global/homes/j/jhayes1/source/JuliaChem.jl/testoutputs/test_intermitent_dense_code.out

#compiled libjeri with gcc, unloaded cudatoolkit which provided a working compiler, but conflicts with Julia cudatoolkit artifacts
# export CXX=/opt/cray/pe/gcc/12.2.0/bin/gcc
# export CC=/opt/cray/pe/gcc/12.2.0/bin/gcc
module load juliaup
module load julia/1.11.4
module unload cudatoolkit

# export PATH=/pscratch/sd/j/jhayes1/software/julia-1.11.4/bin/:$PATH
# module load craype-accel-nvidia80
export CRAY_ACCEL_TARGET=nvidia80

export MPICH_GPU_SUPPORT_ENABLED=0

export JC_path=/pscratch/sd/j/jhayes1/source/JuliaChem.jl


export cpu_getter_script=$JC_path/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/Scripts/run_with_cpu_test.jl

export j_project_path=/pscratch/sd/j/jhayes1/source/JuliaChem.jl/perlmutter_gpu_env
export threads_per_socket=64


export OPENBLAS_NUM_THREADS=$threads_per_socket
export MKL_NUM_THREADS=$threads_per_socket
export JULIA_CUDA_MEMORY_POOL=none

export script_path=$JC_path/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/0.4.4/S22_3_compile2/perlmutter
cd $script_path
export input_file_path=$JC_path/JuliaChem-Papers/DF-RHF-Paper/Inputs/S22_3
echo $input_file_path


# mkdir -p $output_full_path
# cd $output_full_path
export compile_script=/pscratch/sd/j/jhayes1/source/JuliaChem.jl/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/0.4.4/S22_3_compile2/perlmutter/compile.jl
julia --project=$j_project_path --threads=$threads_per_socket --check-bounds=no --math-mode=fast --optimize=3 --inline=yes --compiled-modules=yes $compile_script  &> ./compile.log 
