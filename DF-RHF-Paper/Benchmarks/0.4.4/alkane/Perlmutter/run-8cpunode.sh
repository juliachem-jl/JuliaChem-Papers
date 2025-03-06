#!/bin/bash
#SBATCH -A m4265
#SBATCH -C cpu
#SBATCH -q regular
#SBATCH -t 8:00:00
#SBATCH -N 8
#SBATCH --ntasks-per-node=2
#SBATCH --cpus-per-task=128
#SBATCH -J alk8

# git checkout tags/0.4.4

module load cudatoolkit/12.4
module load julia
module load craype-accel-nvidia80
export CRAY_ACCEL_TARGET=nvidia80

export MPICH_GPU_SUPPORT_ENABLED=0

export JC_path=/pscratch/sd/j/jhayes1/source/JuliaChem.jl

export script_path=$JC_path/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/0.4.4/alkane/Perlmutter
cd $script_path
export input_file_path=$JC_path/JuliaChem-Papers/DF-RHF-Paper/Inputs/alkane
echo $input_file_path
export PATH=/work/LAS/mgordon-lab/jhayes1/languages/julia-1.10.5/bin:$PATH
export cpu_getter_script=$JC_path/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/Scripts/run_with_cpu_test.jl

export j_project_path=/pscratch/sd/j/jhayes1/source/JuliaChem.jl/perl_cpu_env

export sysimg_path=/pscratch/sd/j/jhayes1/source/JuliaChem.jl/JuliaChem_sysimg2.so

export threads_per_socket=64


export OPENBLAS_NUM_THREADS=$threads_per_socket


# export basis_id="cc-pvdz-ri"
# export run_start_index=1
# export number_of_runs=1
# export file_start_index=5
# export file_end_index=6

# export settings_id=DF_RHF_screenedCPU
# export df_exchange_n_blocks=10
# export output_full_path=$script_path/${settings_id}

# mkdir -p $output_full_path
# cd $output_full_path
# srun -N 8 -n 16 --cpu-bind=socket --cpu-bind=v julia -J$sysimg_path --project=$j_project_path --threads=$threads_per_socket --check-bounds=no --math-mode=fast --optimize=3 --inline=yes --compiled-modules=yes $script_path/run.jl $input_file_path $output_full_path $settings_id $basis_id $run_start_index $number_of_runs $file_start_index $file_end_index  &>> $output_full_path/output_${file_start_index}_${file_end_index}.log &
# wait

# export settings_id=DF_RHF_screenedCPU
# export output_full_path=$script_path/${settings_id}_no_sym
# export DF_FOCK_NO_K_SYMMETRY=true
# export DF_FOCK_NO_J_SYMMETRY=true

# mkdir -p $output_full_path
# cd $output_full_path
# srun -N 8 -n 16 --cpu-bind=socket --cpu-bind=v julia -J$sysimg_path --project=$j_project_path --threads=$threads_per_socket --check-bounds=no --math-mode=fast --optimize=3 --inline=yes --compiled-modules=yes $script_path/run.jl $input_file_path $output_full_path $settings_id $basis_id $run_start_index $number_of_runs $file_start_index $file_end_index  &>> $output_full_path/output_${file_start_index}_${file_end_index}.log &
# wait


export basis_id="cc-pvdz-ri"
export run_start_index=1
export number_of_runs=1
export file_start_index=10
export file_end_index=11

# export settings_id=DF_RHF_screenedCPU
# export df_exchange_n_blocks=10
# export output_full_path=$script_path/${settings_id}

# mkdir -p $output_full_path
# cd $output_full_path
# srun -N 8 -n 16 --cpu-bind=socket --cpu-bind=v julia -J$sysimg_path --project=$j_project_path --threads=$threads_per_socket --check-bounds=no --math-mode=fast --optimize=3 --inline=yes --compiled-modules=yes $script_path/run.jl $input_file_path $output_full_path $settings_id $basis_id $run_start_index $number_of_runs $file_start_index $file_end_index  &>> $output_full_path/output_${file_start_index}_${file_end_index}.log &
# wait

# export settings_id=DF_RHF_screenedCPU
# export output_full_path=$script_path/${settings_id}_no_sym
# export DF_FOCK_NO_K_SYMMETRY=true
# export DF_FOCK_NO_J_SYMMETRY=true

# mkdir -p $output_full_path
# cd $output_full_path
# srun -N 8 -n 16 --cpu-bind=socket --cpu-bind=v julia -J$sysimg_path --project=$j_project_path --threads=$threads_per_socket --check-bounds=no --math-mode=fast --optimize=3 --inline=yes --compiled-modules=yes $script_path/run.jl $input_file_path $output_full_path $settings_id $basis_id $run_start_index $number_of_runs $file_start_index $file_end_index  &>> $output_full_path/output_${file_start_index}_${file_end_index}.log &
# wait


# export settings_id=DF_RHF_screenedCPU
# export df_exchange_n_blocks=10
# export output_full_path=$script_path/${settings_id}_4nodes

# mkdir -p $output_full_path
# cd $output_full_path
# srun -N 4 -n 8 --cpu-bind=socket --cpu-bind=v julia -J$sysimg_path --project=$j_project_path --threads=$threads_per_socket --check-bounds=no --math-mode=fast --optimize=3 --inline=yes --compiled-modules=yes $script_path/run.jl $input_file_path $output_full_path $settings_id $basis_id $run_start_index $number_of_runs $file_start_index $file_end_index  &>> $output_full_path/output_${file_start_index}_${file_end_index}.log &
# wait

export basis_id="cc-pvdz-ri"
export run_start_index=1
export number_of_runs=1
export file_start_index=10
export file_end_index=11


export settings_id=DF_RHF_screenedCPU
export df_exchange_n_blocks=10
export output_full_path=$script_path/${settings_id}_8nodes

mkdir -p $output_full_path
cd $output_full_path
srun -N 8 -n 16 --cpu-bind=socket --cpu-bind=v julia -J$sysimg_path --project=$j_project_path --threads=$threads_per_socket --check-bounds=no --math-mode=fast --optimize=3 --inline=yes --compiled-modules=yes $script_path/run.jl $input_file_path $output_full_path $settings_id $basis_id $run_start_index $number_of_runs $file_start_index $file_end_index  &>> $output_full_path/output_${file_start_index}_${file_end_index}.log &
wait

