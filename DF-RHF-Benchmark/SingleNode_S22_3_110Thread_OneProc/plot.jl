include("../Plotting/df_plots.jl")



function main()
    path_to_results = joinpath(@__DIR__, "results/")

    result_file_prefix = joinpath(path_to_results, "S22_3_110Threads_DYNAMIC_JLSE_SKYLAKE")
    number_of_samples = 3
    process_s22_3(path_to_results, result_file_prefix, number_of_samples, 56)
end

main()