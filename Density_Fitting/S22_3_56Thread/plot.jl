include("../Plotting/df_plots.jl")


function process_s22_3(result_file_prefix, number_of_samples)
    
    DF_RHF_BLAS = "DF_RHF_BLAS"
    RHF_HCORE = "RHF_HCORE"
    RHF_run_name = "RHF"
    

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

    process_and_plot_results(run_keys, run_names, run_file_names, RHF_HCORE, RHF_run_name, DF_RHF_BLAS, result_file_prefix, number_of_samples
    ,"S22_3 Density Fitting Speedups vs RHF: 56 Threads", "S22_3")

end
result_file_prefix = "S22_3_56Threads_DYNAMIC_JLSE_SKYLAKE"
number_of_samples = 3
process_s22_3(result_file_prefix, number_of_samples)
