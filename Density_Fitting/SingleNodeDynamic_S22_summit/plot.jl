include("../Plotting/df_plots.jl")

function process_s22_static()
    DF_RHF_BLAS = "DF_RHF_BLAS"
    DF_RHF_TENOP = "DF_RHF_TENOP"
    DF_RHF_GPU = "DF_RHF_GPU"
    RHF_HCORE = "RHF_HCORE"
    RHF_DF_GUESS = "RHF_DF_GUESS"
    RHF_run_name = "RHF"

    run_keys = [RHF_HCORE, RHF_DF_GUESS,  DF_RHF_TENOP, DF_RHF_BLAS, DF_RHF_GPU ]
    run_names = [RHF_run_name, "DF Guess", "DF Tensor", "DF BLAS", "DF GPU" ]


    run_file_paths = []
    path_to_results = joinpath(@__DIR__, "./results_new")
    for s22_number in 1:4
        output_file_path = "$path_to_results/summit_results_$(s22_number)_dynamic_21_84threads_libint_build.data"
        push!(run_file_paths, output_file_path)
        # compare_results_for_file(output_file_path)
    end


    result_file_prefix = "S22_new_libint_build"
    number_of_samples = 3

    process_and_plot_results(run_keys, run_names, run_file_paths,
        RHF_HCORE, RHF_run_name, DF_RHF_BLAS, result_file_prefix, number_of_samples,
        "S22 Density Fitting Speedups vs RHF: 42 Threads One GPU", "S22")


end

process_s22_static()
