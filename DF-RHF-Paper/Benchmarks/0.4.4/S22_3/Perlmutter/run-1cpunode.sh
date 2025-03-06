#!/bin/bash
#SBATCH -A m4265
#SBATCH -C cpu
#SBATCH -q regular
#SBATCH -t 24:00:00
#SBATCH -N 1
#SBATCH --ntasks-per-node=2
#SBATCH --cpus-per-task=64
#SBATCH -J S22_3
#SBATCH --hint=nomultithread

# git checkout tags/0.4.4

module load cudatoolkit/12.4
module load julia
module load craype-accel-nvidia80
export CRAY_ACCEL_TARGET=nvidia80

export MPICH_GPU_SUPPORT_ENABLED=0

export JC_path=/pscratch/sd/j/jhayes1/source/JuliaChem.jl

export script_path=$JC_path/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/0.4.4/S22_3/Perlmutter
cd $script_path
export input_file_path=$JC_path/JuliaChem-Papers/DF-RHF-Paper/Inputs/S22_3
echo $input_file_path
export PATH=/work/LAS/mgordon-lab/jhayes1/languages/julia-1.10.5/bin:$PATH
export cpu_getter_script=$JC_path/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/Scripts/run_with_cpu_test.jl

export j_project_path=/pscratch/sd/j/jhayes1/source/JuliaChem.jl/perl_cpu_env

export sysimg_path=/pscratch/sd/j/jhayes1/source/JuliaChem.jl/JuliaChem_sysimg.so

export threads_per_socket=64


export OPENBLAS_NUM_THREADS=$threads_per_socket


export basis_id="6-311++G_2d_2p_"
export run_start_index=1
export number_of_runs=3
export file_start_index=1
export file_end_index=25


export settings_id=DF_RHF_screenedCPU
export df_exchange_n_blocks=10
export output_full_path=$script_path/${settings_id}

mkdir -p $output_full_path
cd $output_full_path
srun -N 1 -n 2 --cpu-bind=socket --cpu-bind=v julia -J$sysimg_path --project=$j_project_path --threads=$threads_per_socket --check-bounds=no --math-mode=fast --optimize=3 --inline=yes --compiled-modules=yes $script_path/run.jl $input_file_path $output_full_path $settings_id $basis_id $run_start_index $number_of_runs $file_start_index $file_end_index  &>> $output_full_path/output.log &
wait


export settings_id=DF_RHF_denseCPU
export df_exchange_n_blocks=10
export output_full_path=$script_path/${settings_id}

mkdir -p $output_full_path
cd $output_full_path
srun -N 1 -n 2 --cpu-bind=socket --cpu-bind=v julia -J$sysimg_path --project=$j_project_path --threads=$threads_per_socket --check-bounds=no --math-mode=fast --optimize=3 --inline=yes --compiled-modules=yes $script_path/run.jl $input_file_path $output_full_path $settings_id $basis_id $run_start_index $number_of_runs $file_start_index $file_end_index  &>> $output_full_path/output.log &
wait




# export settings_id=RHF_staticCPU
# export output_full_path=$script_path/${settings_id}
# export OPENBLAS_NUM_THREADS=$threads_per_socket
# export MKL_NUM_THREADS=$threads_per_socket

# mkdir -p $output_full_path

# srun -N 1 -n 2  --cpu-bind=socket --cpu-bind=v julia -J$sysimg_path --project=$j_project_path --threads=$threads_per_socket --check-bounds=no --math-mode=fast --optimize=3 --inline=yes --compiled-modules=yes $script_path/run.jl $input_file_path $output_full_path $settings_id $basis_id $run_start_index $number_of_runs $file_start_index $file_end_index  &>> $output_full_path/output.log &
# wait

