#!/bin/bash
#SBATCH -A m4265
#SBATCH -C cpu
#SBATCH -q regular
#SBATCH -t 24:00:00
#SBATCH -N 8
#SBATCH --ntasks-per-node=2
#SBATCH --cpus-per-task=64
#SBATCH -J alkane_scaling
#SBATCH --hint=nomultithread

# git checkout tags/0.4.3

module load julia

export JC_path=/pscratch/sd/j/jhayes1/source/JuliaChem.jl

export script_path=$JC_path/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/0.4.3/alkane/perlmutter
cd $script_path
export input_file_path=$JC_path/JuliaChem-Papers/DF-RHF-Paper/Inputs/alkane
echo $input_file_path
export PATH=/work/LAS/mgordon-lab/jhayes1/languages/julia-1.10.5/bin:$PATH
export cpu_getter_script=$JC_path/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/Scripts/run_with_cpu_test.jl

export j_project_path=/pscratch/sd/j/jhayes1/source/JuliaChem.jl/perl_cpu_env

export threads_per_socket=64


export OPENBLAS_NUM_THREADS=$threads_per_socket
export MKL_NUM_THREADS=$threads_per_socket


export basis_id="cc-pvdz-ri"
export run_start_index=1
export number_of_runs=1
export file_start_index=4
export file_end_index=12


#output the host list to the output file 
echo "hostnames: $hostnames" &>> $output_full_path/output_${file_start_index}_${file_end_index}.log

export OPENBLAS_NUM_THREADS=$threads_per_socket
export MKL_NUM_THREADS=$threads_per_socket

export settings_id=DF_RHF_screenedCPU
export output_full_path=$script_path/${settings_id}_scaling8
mkdir -p $output_full_path

srun -N 4 -n 8 --cpu-bind=socket --cpu-bind=v julia --project=$j_project_path --threads=$threads_per_socket --check-bounds=no --math-mode=fast --optimize=3 --inline=yes --compiled-modules=yes $script_path/run.jl $input_file_path $output_full_path $settings_id $basis_id $run_start_index $number_of_runs $file_start_index $file_end_index  &>> $output_full_path/output_${file_start_index}_${file_end_index}.log &
wait


export settings_id=RHF_staticCPU
export output_full_path=$script_path/${settings_id}_scaling8
export OPENBLAS_NUM_THREADS=$threads_per_socket
export MKL_NUM_THREADS=$threads_per_socket



mkdir -p $output_full_path

srun -N 4 -n 8  --cpu-bind=socket --cpu-bind=v julia --project=$j_project_path --threads=$threads_per_socket --check-bounds=no --math-mode=fast --optimize=3 --inline=yes --compiled-modules=yes $script_path/run.jl $input_file_path $output_full_path $settings_id $basis_id $run_start_index $number_of_runs $file_start_index $file_end_index  &>> $output_full_path/output_${file_start_index}_${file_end_index}.log &
wait
