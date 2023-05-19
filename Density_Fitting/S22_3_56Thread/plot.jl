include("../Plotting/df_plots.jl")
DF_RHF_BLAS = "DF_RHF_BLAS"
RHF_HCORE = "RHF_HCORE"
RHF_run_name = "RHF"

function process_s22_3_results(run_keys, run_names, run_file_paths, rhf_run_key, rhf_run_name, df_run_key, result_file_prefix, number_of_samples)

    number_of_runs = length(run_keys)
    number_of_files = length(run_file_paths)

    avg_run_times = zeros(number_of_files,number_of_runs)
    avg_iteration_one_times = zeros(number_of_files,number_of_runs)
    avg_iteration_two_times = zeros(number_of_files,number_of_runs)

    energies = zeros(number_of_files,number_of_runs)
    number_of_basis_functions = zeros(Int64, number_of_files)
    number_of_aux_basis_functions = zeros(Int64, number_of_files)

    file_index = 1
    file_results = []
    for path in run_file_paths
        results =  deserialize(path)
        push!(file_results,results)
        run_times = zeros(number_of_runs, number_of_samples)


        basis_count, aux_basis_count = get_number_of_basis_functions(results, rhf_run_key, df_run_key)
        number_of_basis_functions[file_index] = basis_count
        number_of_aux_basis_functions[file_index] = aux_basis_count
                
        avg_iteration_one_times[file_index, :] = calculate_average_iteration(results, run_keys, 1)
        avg_iteration_two_times[file_index, :] = calculate_average_iteration(results, run_keys, 2)
        
        run_index = 1
        for run_key in run_keys
            run_times[run_index, :] .= get_runtimes(results, run_key)
            avg_run_times[file_index,run_index] = calculate_average_runtime(results, run_key)            
            energies[file_index,run_index] = get_result_run_energy(results, run_key)
            run_index += 1
        end
        file_prefix = "$(result_file_prefix)_$(file_index)" 
        create_run_time_csv(run_times, run_keys, run_names, file_prefix)
        file_index += 1
    end

    create_Δ_E_csv(rhf_run_key, rhf_run_name, energies, run_keys, run_names, result_file_prefix)
    create_avg_runtime_csv(avg_run_times, run_names, result_file_prefix)
    create_iteration_time_csv(avg_iteration_one_times, run_names, result_file_prefix,1)
    create_iteration_time_csv(avg_iteration_two_times, run_names, result_file_prefix,2)
    create_basis_count_csv(number_of_basis_functions, number_of_aux_basis_functions, result_file_prefix)
    plot_df_algorithm_speedups(rhf_run_key, avg_run_times, run_keys,run_names, result_file_prefix, "S22_3 Density Fitting Speedups vs RHF: 56 Threads", "S22_3")
    plot_df_algorithm_speedups(rhf_run_key, avg_iteration_one_times, run_keys,run_names, "$(result_file_prefix)_iteration1", "Density Fitting Speedups vs RHF: Iteration 1", "S22_3")
    plot_df_algorithm_speedups(rhf_run_key, avg_iteration_two_times, run_keys,run_names, "$(result_file_prefix)_iteration2", "Density Fitting Speedups vs RHF: Iteration 2", "S22_3")


end 

function process_s22_3(result_file_prefix, number_of_samples)


    run_keys = [RHF_HCORE, DF_RHF_BLAS]
    run_names = [RHF_run_name, "DF BLAS"]

    run_file_names = []
    path_to_results = joinpath(@__DIR__, "results/")
    validate_results(path_to_results)

    output_files = readdir(path_to_results)
    output_file_paths = path_to_results .* output_files
    for data_path in output_file_paths
        if !contains(data_path, ".data")
            continue
        end
        push!(run_file_names, data_path)
    end

    process_s22_3_results(run_keys, run_names, run_file_names, RHF_HCORE, RHF_run_name, DF_RHF_BLAS, result_file_prefix, number_of_samples)

end
result_file_prefix = "S22_3_56Threads_DYNAMIC_JLSE_SKYLAKE"
number_of_samples = 3
process_s22_3(result_file_prefix, number_of_samples)
