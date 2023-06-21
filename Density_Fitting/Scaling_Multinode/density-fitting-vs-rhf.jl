include("../benchmark.jl")
using Serialization
using JuliaChem
using MPI

function run_test(input_file_path:: String, results_file_output::String, number_of_samples::Int, basis, aux_basis, startup_file_path)
    println("JACKSON HAYES IS CONFUSED")
    println("Running RHF vs DF-RHF scaling:  $input_file_path")
    test_results = Dict()
    DF_RHF_BLAS = "DF_RHF_BLAS"
    RHF_HCORE = "RHF_HCORE"

    test_results[DF_RHF_BLAS] = Dict()
    test_results[RHF_HCORE] = Dict()

    guess = "hcore"
    contraction_mode_BLAS = "BLAS"
    load = "static"
    start_up_basis = "6-31G"
    start_up_aux_basis = "cc-pVDZ-JKFIT"

    for iter in 1:number_of_samples
        run_rhf(startup_file_path, start_up_basis, guess, load)
        do_named_run_rhf(test_results, iter, RHF_HCORE, input_file_path, basis, guess, load)
        run_df_rhf(startup_file_path, start_up_basis ,start_up_aux_basis, false, guess, contraction_mode_BLAS, load)
        do_named_run_dfrhf(test_results, iter, DF_RHF_BLAS, input_file_path, basis, aux_basis, guess, false, contraction_mode_BLAS, load)
    end
    if MPI.Comm_rank(MPI.COMM_WORLD) == 0
        serialize(results_file_output, test_results)
    end
end


function main(water_number)
    file_name = "water_$(water_number)"
    file_path = joinpath(@__DIR__, "inputs/$(file_name).json")
    startup_file_path = joinpath(@__DIR__,"../start_up.json")
    startup_df_file_path = joinpath(@__DIR__,"../start_up_df.json")
    
    startup_file_path = joinpath(@__DIR__, startup_file_path)
    startup_df_file_path = joinpath(@__DIR__, startup_df_file_path)
    
    JuliaChem.initialize()
    result_path = joinpath(@__DIR__, "results/$(file_name)_results_$(MPI.Comm_size(MPI.COMM_WORLD))_ranks.data")

    number_of_samples = 1

    run_test(file_path, result_path, number_of_samples, "6-31G", "cc-pVDZ-JKFIT", startup_file_path)
    
    JuliaChem.finalize()
end

main(ARGS[1])
