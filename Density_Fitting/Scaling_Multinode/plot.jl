include("../Plotting/df_plots.jl")
using Serialization

function main()
    DF_RHF_BLAS = "DF_RHF_BLAS"
    RHF_HCORE = "RHF_HCORE"
    path_to_results = joinpath(@__DIR__, "results/")
    water_numbers = [10]
    for water_number in water_numbers
        result_file_prefix = "$(path_to_results)water_$(water_number)_results_2_ranks.data"
        results =  deserialize(result_file_prefix)
        basis_count, aux_basis_count = get_number_of_basis_functions(results, RHF_HCORE,DF_RHF_BLAS)
        println("Water $(water_number)")
        println("Basis Count: $(basis_count)")
        println("Aux Basis Count: $(aux_basis_count)")
        println("Density Fitted RHF time: $(results[DF_RHF_BLAS][1]["Run_Time"])")
        println("RHF time: $(results[RHF_HCORE][1]["Run_Time"])")
        molecule = results[DF_RHF_BLAS][1]["Molecule"]
        println("Molecule #atoms: $(length(molecule["symbols"]))")
    end

end

main()