include("../Plotting/df_plots.jl")

function main()
    result_file_prefix = "S22_3_100Threads_DYNAMIC_JLSE_SKYLAKE"
    number_of_samples = 3
    path_to_results = joinpath(@__DIR__, "results/")
    
    process_s22_3(path_to_results, result_file_prefix, number_of_samples, 110)    
end

main()