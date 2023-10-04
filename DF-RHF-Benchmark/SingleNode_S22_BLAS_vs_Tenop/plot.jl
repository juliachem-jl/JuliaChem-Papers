include("../Plotting/df_plots.jl")
using Serialization

function main()


    RHF_HCORE_STATIC = "RHF_HCORE_STATIC"
    DF_RHF_BLAS_STATIC = "DF_RHF_BLAS_STATIC"
    DF_RHF_TENOP_STATIC = "DF_RHF_BLAS_STATIC"
    
    RHF_HCORE_STATIC_name = "RHF Static"
    DF_RHF_BLAS_STATIC_name  = "DF-RHF Static BLAS"
    DF_RHF_TENOP_STATIC_name  = "DF-RHF Static Tensor"


    

    run_keys = [RHF_HCORE_STATIC, DF_RHF_BLAS_STATIC, DF_RHF_TENOP_STATIC]
    run_names = [RHF_HCORE_STATIC_name, DF_RHF_BLAS_STATIC_name, DF_RHF_TENOP_STATIC_name]

    path_to_results = joinpath(@__DIR__, "results/")
    result_file_prefix = joinpath(path_to_results, "S22_Static_BLASvTensor_55Threads")

    number_of_run_types = length(run_keys)
    number_of_files = 5
    
    avg_iteration_time = zeros(number_of_files, number_of_run_types) #average of all iterations
    avg_iteration_one_times = zeros(number_of_files,number_of_run_types)

    for s22_index in 1:number_of_files
        println("s22_index")
        data_file_path = "$(path_to_results)S22_1NODE_38threads_results_$(s22_index)_compare_static_dynamic.data"
        results =  deserialize(data_file_path)
        run_index = 1
        avg_iteration_one_times[s22_index, :] = calculate_average_iteration(results, run_keys, 1)

        for run_key in run_keys

            avg_iteration_time[s22_index, run_index] = calculate_average_runtime_for_comparison(results, run_key, 10000) #avg iteration time for all iterations
            run_index += 1
        end
    end
    create_avg_iteration_csv(avg_iteration_time, run_names, result_file_prefix)
    create_iteration_time_csv(avg_iteration_one_times, run_names, result_file_prefix,1)


end


function DO_NOTUSE__DELETE(run_keys, run_names, run_file_paths,
    rhf_run_key, rhf_run_name, df_run_key, result_file_prefix, number_of_samples, scf_speedup_title, test_set_name)

number_of_run_types = length(run_keys)
number_of_files = length(run_file_paths)

avg_run_times = zeros(number_of_files,number_of_run_types)
avg_iteration_time = zeros(number_of_files, number_of_run_types) #average of all iterations
avg_iteration_one_times = zeros(number_of_files,number_of_run_types)
avg_iteration_two_times = zeros(number_of_files,number_of_run_types)
scf_iteration_count = zeros(number_of_files,number_of_run_types, number_of_samples)

energies = zeros(number_of_files,number_of_run_types)
number_of_basis_functions = zeros(Int64, number_of_files)
number_of_aux_basis_functions = zeros(Int64, number_of_files)

speedups = zeros(number_of_files, number_of_run_types)
speedup_iteration_average_runtimes = zeros(number_of_files, number_of_run_types, 2) ## the averate iteration runtimes that went in to the speedup calculation


run_keys_without_rhf = run_keys[1:end .!= findfirst(x->x == rhf_run_key, run_keys)]

file_index = 1
file_results = []
for path in run_file_paths
   results =  deserialize(path)        
   push!(file_results,results)
   run_times = zeros(number_of_run_types, number_of_samples)

   basis_count, aux_basis_count = get_number_of_basis_functions(results, rhf_run_key, df_run_key)
   number_of_basis_functions[file_index] = basis_count
   number_of_aux_basis_functions[file_index] = aux_basis_count
           
   avg_iteration_one_times[file_index, :] = calculate_average_iteration(results, run_keys, 1)
   avg_iteration_two_times[file_index, :] = calculate_average_iteration(results, run_keys, 2)
   scf_iteration_count[file_index, :,:] = calculate_scf_iteration_count(results, run_keys, number_of_samples)

   run_index = 1
   for run_key in run_keys
       run_times[run_index, :] .= get_runtimes(results, run_key)
       avg_run_times[file_index,run_index] = calculate_average_runtime(results, run_key)            
       energies[file_index,run_index] = get_result_run_energy(results, run_key)
       avg_iteration_time[file_index, run_index] = calculate_average_runtime_for_comparison(results, run_key, 10000) #avg iteration time for all iterations
       run_index += 1
   end
   speedup_comarison_index = 1
   for run_key in run_keys_without_rhf
       speedup, rhf_avg_iteration_runtime, comparison_avg_iteration_runtime = calculate_speedup(results, rhf_run_key, run_key)
       speedup_iteration_average_runtimes[file_index, speedup_comarison_index, 1] = rhf_avg_iteration_runtime
       speedup_iteration_average_runtimes[file_index, speedup_comarison_index, 2] = comparison_avg_iteration_runtime
       speedups[file_index, speedup_comarison_index] = speedup
       speedup_comarison_index += 1
   end
   file_prefix = "$(result_file_prefix)_$(file_index)" 
   create_run_time_csv(run_times, run_keys, run_names, file_prefix)
   file_index += 1
end

create_Δ_E_csv(rhf_run_key, rhf_run_name, energies, run_keys, run_names, result_file_prefix)
create_iteration_count_csv(scf_iteration_count, run_names, result_file_prefix)
create_avg_runtime_csv(avg_run_times, run_names, result_file_prefix)
create_avg_iteration_csv(avg_iteration_time, run_names, result_file_prefix)
# create_iteration_time_csv(avg_iteration_one_times, run_names, result_file_prefix,1)
# create_iteration_time_csv(avg_iteration_two_times, run_names, result_file_prefix,2)
plot_df_iteration_speedups(number_of_basis_functions, avg_iteration_one_times, rhf_run_key, run_keys,run_names,"$(result_file_prefix)_iteration1", "$(test_set_name) Density Fitting Speedups vs RHF: Iteration 1")
plot_df_iteration_speedups(number_of_basis_functions, avg_iteration_two_times, rhf_run_key, run_keys,run_names,"$(result_file_prefix)_iteration2", "$(test_set_name) Density Fitting Speedups vs RHF: Iteration 2")

create_basis_count_csv(number_of_basis_functions, number_of_aux_basis_functions, result_file_prefix)

plot_df_scf_speedups(speedups, rhf_run_key, run_keys, run_keys_without_rhf, result_file_prefix, scf_speedup_title, test_set_name)
# plot_time_vs_basis_function(number_of_basis_functions, avg_run_times, run_names, "$(result_file_prefix)_avg_scf_time", "$(test_set_name) Iteration Time vs Basis Function Count")
# plot_time_vs_basis_function(number_of_basis_functions, avg_iteration_one_times, run_names, "$(result_file_prefix)_avg_iteration1_time", "$(test_set_name) Iteration 1 Average Time vs Basis Function Count")
# plot_time_vs_basis_function(number_of_basis_functions, avg_iteration_two_times, run_names, "$(result_file_prefix)_avg_iteration2_time", "$(test_set_name) Iteration 2 Average Time vs Basis Function Count")
end 


main()