#!/bin/bash

#SBATCH --time=24:00:00   # walltime limit (HH:MM:SS)
#SBATCH --nodes=1   # number of nodes
#SBATCH --ntasks-per-node=36   
#SBATCH --constraint=skylake
#SBATCH --job-name="s22_3_18thread"
#SBATCH --mail-user=jhayes1@iastate.edu   # email address
#SBATCH --mail-type=BEGIN
#SBATCH --mail-type=END
#SBATCH --mail-type=FAIL


# git checkout tags/0.4.3

lscpu


export script_path=/work/LAS/mgordon-lab/jhayes1/source/JuliaChem.jl/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/0.4.1/S22_3/Nova-IASTATE-18threads
cd $script_path
export input_file_path=/work/LAS/mgordon-lab/jhayes1/source/JuliaChem.jl/JuliaChem-Papers/DF-RHF-Paper/Inputs/S22_3
echo $input_file_path

export PATH=/work/LAS/mgordon-lab/jhayes1/languages/julia-1.10.5/bin:$PATH



export cpu_getter_script=/work/LAS/mgordon-lab/jhayes1/source/JuliaChem.jl/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/0.4.1/S22_3/Nova-IASTATE/run_with_cpu_test.jl

#run the core getter script and get result into a variable usable by this script 
cpu_metadata=$(julia $cpu_getter_script)
#split the metadata into an array based on comma separated values
cpu_metadata_array=(${cpu_metadata//,/ })
echo "cpu_metadata_array: ${cpu_metadata_array[@]}" #ncpu,n_socket,threads,threads_per_core,cores_per_socket



export threads=${cpu_metadata_array[2]}
export OMP_NUM_THREADS=${cpu_metadata_array[2]}
export MKL_DYNAMIC=false


export basis_id="6-311++G_2d_2p_"
export run_start_index=1
export number_of_runs=5

#DF_RHF_screenedCPU_1_rank
export settings_id=DF_RHF_screenedCPU_1_rank
export output_full_path=$script_path/$settings_id
mkdir -p $output_full_path
julia --threads=$threads --check-bounds=no --math-mode=fast --optimize=3 --inline=yes $script_path/run.jl $input_file_path $output_full_path $settings_id $basis_id $run_start_index $number_of_runs &>> $output_full_path/output.log

# #RHF_staticCPU_1_rank
export settings_id=RHF_staticCPU_1_rank
export output_full_path=$script_path/$settings_id
mkdir -p $output_full_path
julia --threads=$threads --check-bounds=no --math-mode=fast --optimize=3 --inline=yes $script_path/run.jl $input_file_path $output_full_path $settings_id $basis_id $run_start_index $number_of_runs &>> $output_full_path/output.log

#RHF_dynamicCPU_1_rank
export settings_id=RHF_dynamicCPU_1_rank
export output_full_path=$script_path/$settings_id
mkdir -p $output_full_path
julia --threads=$threads --check-bounds=no --math-mode=fast --optimize=3 --inline=yes $script_path/run.jl $input_file_path $output_full_path $settings_id $basis_id $run_start_index $number_of_runs &>> $output_full_path/output.log


#DF_RHF_screenedCPU_as_guess_1_rank
export settings_id=DF_RHF_screenedCPU_as_guess_1_rank
export output_full_path=$script_path/$settings_id
mkdir -p $output_full_path
julia --threads=$threads --check-bounds=no --math-mode=fast --optimize=3 --inline=yes $script_path/run.jl $input_file_path $output_full_path $settings_id $basis_id $run_start_index $number_of_runs &>> $output_full_path/output.log
