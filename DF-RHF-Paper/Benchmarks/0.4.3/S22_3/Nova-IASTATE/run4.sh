#!/bin/bash

#SBATCH --time=06:00:00   # walltime limit (HH:MM:SS)
#SBATCH --nodes=1   # number of nodes
#SBATCH --ntasks-per-node=48   
#SBATCH --constraint skylake
#SBATCH --job-name="s22_3"
#SBATCH --mail-user=jhayes1@iastate.edu   # email address
#SBATCH --mail-type=BEGIN
#SBATCH --mail-type=END
#SBATCH --mail-type=FAIL


# git checkout tags/0.4.1
lscpu 

export script_path=/work/LAS/mgordon-lab/jhayes1/source/JuliaChem.jl/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/0.4.1/S22_3/Nova-IASTATE
cd $script_path
export input_file_path=/work/LAS/mgordon-lab/jhayes1/source/JuliaChem.jl/JuliaChem-Papers/DF-RHF-Paper/Inputs/S22_3
echo $input_file_path

export PATH=/work/LAS/mgordon-lab/jhayes1/languages/julia-1.10.5/bin:$PATH


export threads=28
export OMP_NUM_THREADS=$threads
export MKL_DYNAMIC=false


export basis_id="6-311++G_2d_2p_"
export run_start_index=1
export number_of_runs=5

#DF_RHF_screenedCPU_as_guess_1_rank
export settings_id=DF_RHF_screenedCPU_as_guess_1_rank
export output_full_path=$script_path/$settings_id
mkdir -p $output_full_path
julia --threads=$threads --check-bounds=no --math-mode=fast --optimize=3 --inline=yes $script_path/run.jl $input_file_path $output_full_path $settings_id $basis_id $run_start_index $number_of_runs &>> $output_full_path/output.log
