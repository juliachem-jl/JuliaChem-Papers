include("./benchmark.jl")
using Serialization
using JuliaChem

function run_test(input_file_path:: String, results_file_output::String, number_of_samples::Int, basis, aux_basis, startup_file_path)
    println("Running RHF vs DF-RHF scaling:  $input_file_path")
    test_results = Dict()
    DF_RHF_BLAS = "DF_RHF_BLAS"
    RHF_HCORE = "RHF_HCORE"

    test_results[DF_RHF_BLAS] = Dict()
    test_results[RHF_HCORE] = Dict()

    guess = "hcore"
    contraction_mode_BLAS = "BLAS"
    load = "dynamic"
    start_up_basis = "6-31G"
    start_up_aux_basis = "cc-pVDZ-JKFIT"

    for iter in 1:number_of_samples
        run_rhf(startup_file_path, start_up_basis, guess, load)
        do_named_run_rhf(test_results, iter, RHF_HCORE, input_file_path, basis, guess, load)

        run_df_rhf(startup_file_path, start_up_basis ,start_up_aux_basis, false, guess, contraction_mode_BLAS, load)
        do_named_run_dfrhf(test_results, iter, DF_RHF_BLAS, input_file_path, basis, aux_basis, guess, false, contraction_mode_BLAS, load)
    end

    serialize(results_file_output, test_results)
end


function get_file_paths(inputs_dir)
    S22_3_directory = joinpath(@__DIR__, inputs_dir)
    input_file_paths = readdir(S22_3_directory)
    input_file_paths .= S22_3_directory .* input_file_paths
    return input_file_paths 
end

function main()
    water_number = 10
    file_name = "water_$(water_number)"
    file_path = joinpath(@__DIR__, "inputs/$(file_name).json")
    result_path = joinpath(@__DIR__, "results/$(file_name)_results.data")
    startup_file_path = "./start_up.json"
    startup_df_file_path = "./start_up_df.json"
    
    startup_file_path = joinpath(@__DIR__, startup_file_path)
    startup_df_file_path = joinpath(@__DIR__, startup_df_file_path)
    
    JuliaChem.initialize()
    
    number_of_samples = 3

    run_test(file_path, result_path, number_of_samples, "6-31G", "cc-pVDZ-JKFIT", startup_file_path)
    
    JuliaChem.finalize()
end

main()
