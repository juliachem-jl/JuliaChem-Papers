# include("../Plotting/df_plots.jl")
using Serialization

function main()
    path_to_results = joinpath(@__DIR__, "results/")
    water_numbers = [10]
    for water_number in water_numbers
        result_file_prefix = "$(path_to_results)water_$(water_number)_results.data"
        results =  deserialize(result_file_prefix)
        number_of_samples = length(keys(results["RHF_HCORE"]))

        println(results)
    end

end

main()