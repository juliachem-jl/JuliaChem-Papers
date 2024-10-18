# git checkout tags/0.4.1

#change directory to the directory of this script 
cd "$(dirname "$0")"

input_file_path=$(realpath ../../../../Inputs/S22_3_small)

export PATH=/opt/julia-1.10.5/bin/julia:$PATH
# for local run only 
LD_LIBRARY_PATH=""

basis_id=cc-pvdz-ri
run_start_index=1
number_of_runs=3

#DF_RHF_screenedCPU_1_rank
# settings_id=DF_RHF_screenedCPU_1_rank
# mkdir -p $settings_id
# output_full_path=$(realpath $settings_id)
# julia --threads=12 --check-bounds=no --math-mode=fast --optimize=3 --inline=yes ./run.jl $input_file_path $output_full_path $settings_id $basis_id $run_start_index $number_of_runs &>> $output_full_path/output.log

#RHF_staticCPU_1_rank
settings_id=RHF_staticCPU_1_rank
mkdir -p $settings_id
output_full_path=$(realpath $settings_id)
julia --threads=12 --check-bounds=no --math-mode=fast --optimize=3 --inline=yes ./run.jl $input_file_path $output_full_path $settings_id $basis_id $run_start_index $number_of_runs &>> $output_full_path/output.log


