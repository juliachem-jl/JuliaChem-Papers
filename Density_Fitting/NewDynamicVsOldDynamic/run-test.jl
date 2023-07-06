include("../benchmark.jl")
using Serialization
using MPI

function run_test(input_file_path:: String, results_file_output::String, 
    number_of_samples::Int, basis, startup_file_path)

    println("Running RHF test: $input_file_path")
    # run to compile ignore timings for these
    test_results = Dict()
    
    RHF_HCORE = "RHF_HCORE"

    test_results[RHF_HCORE] = Dict()

    guess = "hcore"
    contraction_mode_BLAS = "BLAS"
    dynamic_load = "dynamic"
    start_up_basis = "6-31G"

    for iter in 1:number_of_samples
        run_rhf(startup_file_path, start_up_basis, guess, dynamic_load)
        do_named_run_rhf(test_results, iter, RHF_HCORE, input_file_path, basis, guess, dynamic_load, 3)
    end

    serialize(results_file_output, test_results)
end

function main()
    JuliaChem.initialize()

    number_of_samples = 3
    startup_file_path = "../start_up.json"
    
    startup_file_path = joinpath(@__DIR__, startup_file_path)
    # water_file_name = "water_11.9765"
    # water_file_name = "water_7.6"
    input_file_path =  joinpath(@__DIR__, "../S22/07_MP2.json")
   
    run_test(input_file_path, "./results/07_MP2_$(MPI.Comm_rank(MPI.COMM_WORLD))_ranks_oldalgorithm.data", number_of_samples, "6-31G*", startup_file_path)

    
    JuliaChem.finalize()
end

main()

