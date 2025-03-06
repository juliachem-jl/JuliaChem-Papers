#!/bin/bash
#SBATCH -A m4265
#SBATCH -C gpu
#SBATCH -q debug
#SBATCH -t 30:00
#SBATCH -N 1
#SBATCH --ntasks-per-node=1
#SBATCH --cpus-per-task=128
#SBATCH -J graphene
#SBATCH --hint=nomultithread

# git checkout tags/0.4.3

module load julia
# module load openmpi
# lscpu

export JC_path=/pscratch/sd/j/jhayes1/source/JuliaChem.jl

export script_path=$JC_path/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/0.4.3/graphene/perlmutter
cd $script_path
export input_file_path=$JC_path/JuliaChem-Papers/DF-RHF-Paper/Inputs/graphene
echo $input_file_path
export PATH=/work/LAS/mgordon-lab/jhayes1/languages/julia-1.10.5/bin:$PATH
export cpu_getter_script=$JC_path/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/Scripts/run_with_cpu_test.jl

export j_project_path=/pscratch/sd/j/jhayes1/source/JuliaChem.jl/perl_cpu_env

export basis_id="cc-pvdz-ri"
export run_start_index=1
export number_of_runs=1
export file_start_index=1
export file_end_index=4



# DF_RHF_screenedCPU_1_rank
export OPENBLAS_NUM_THREADS=64


#DF_RHF_screenedCPU_1_rank
export settings_id=DF_RHF_screenedCPU_1_rank
export output_full_path=$script_path/${settings_id}_gpunode_10block

mkdir -p $output_full_path


# srun -N 1 -n 1  --cpu-bind=v echo hello &>> $output_full_path/output_${file_start_index}_${file_end_index}.log

# echo precompiling &>> $output_full_path/output_${file_start_index}_${file_end_index}.log
# julia --project=$j_project_path -e 'using Pkg; Pkg.instantiate(); '
# julia --project=$j_project_path  -e 'using Pkg; Pkg.precompile(); '
# echo running &>> $output_full_path/output_${file_start_index}_${file_end_index}.log


srun -N 1 -n 1 --cpu-bind=socket --cpu-bind=v julia --project=$j_project_path --threads=64 --check-bounds=no $script_path/run.jl $input_file_path $output_full_path $settings_id $basis_id $run_start_index $number_of_runs $file_start_index $file_end_index  &>> $output_full_path/output_${file_start_index}_${file_end_index}.log
