#!/bin/bash
#SBATCH -A m4265
#SBATCH -C gpu
#SBATCH -q regular
#SBATCH -t 4:00:00
#SBATCH -N 1
#SBATCH --ntasks-per-node=1
#SBATCH --gpus-per-task=4
#SBATCH -c 128
#SBATCH -J S22_3
#SBATCH -o /global/homes/j/jhayes1/source/JuliaChem.jl/testoutputs/test_intermitent_dense_code.out

# git checkout tags/0.4.1

export script_path=/pscratch/sd/j/jhayes1/source/JuliaChem.jl/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/0.4.1/S22_3/Perlmutter

cd $script_path


export input_file_path=/pscratch/sd/j/jhayes1/source/JuliaChem.jl/JuliaChem-Papers/DF-RHF-Paper/Inputs/S22_3

echo $input_file_path

# export JULIA_DEPOT_PATH=/lus/flare/projects/CSC249ADSE16_CNDA/jhayes1/languages/julia_depot
# export PATH="/lus/flare/projects/CSC249ADSE16_CNDA/jhayes1/languages/julia-1.10.5/bin":$PATH
module load julia 
export threads=64
export OMP_NUM_THREADS=$threads
export MKL_DYNAMIC=false


export basis_id="6-311++G_2d_2p_"
export run_start_index=1
export number_of_runs=5

#DF_RHF_screenedCPU_as_guess_1_rank
export settings_id=DF_RHF_screenedCPU_as_guess_1_rank
export output_full_path=$script_path/$settings_id
srun mkdir -p $output_full_path
srun -n 1 -c 128  julia --threads=$threads --check-bounds=no --math-mode=fast --optimize=3 --inline=yes $script_path/run.jl $input_file_path $output_full_path $settings_id $basis_id $run_start_index $number_of_runs &>> $output_full_path/output.log
