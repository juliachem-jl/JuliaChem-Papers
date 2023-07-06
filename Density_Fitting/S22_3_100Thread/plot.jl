include("../Plotting/df_plots.jl")

function main()
    result_file_prefix = "S22_3_100Threads_DYNAMIC_JLSE_SKYLAKE"
    number_of_samples = 3
    path_to_results = joinpath(@__DIR__, "results/")
 
    DF_RHF_BLAS = "DF_RHF_BLAS"
    RHF_HCORE = "RHF_HCORE"
    RHF_run_name = "RHF"    

    run_keys = [RHF_HCORE, DF_RHF_BLAS]
    run_names = [RHF_run_name, "DF BLAS"]

    process_s22_3(path_to_results, result_file_prefix, number_of_samples, 110, run_keys, run_names, RHF_run_name ,RHF_HCORE,  DF_RHF_BLAS)    
end

main()