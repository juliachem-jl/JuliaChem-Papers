include("../benchmark.jl")
using Serialization
using Pkg
using Random
using LinearAlgebra
using BLISBLAS
using BenchmarkTools
using MPI
using ThreadPinning
using Dates

function run_test(input_file_path:: String, results_file_output::String, number_of_samples::Int, basis, aux_basis, startup_file_path)
    println("Running RHF vs DF-RHF vs DF guess RHF test: $input_file_path")
    # run to compile ignore timings for these
    test_results = Dict()
    
    DF_RHF_BLAS = "DF_RHF_BLAS"
    RHF_HCORE = "RHF_HCORE"
    DF_GUESS = "DF_RHF_GUESS"

    test_results[DF_RHF_BLAS] = Dict()
    test_results[DF_GUESS] = Dict()
    test_results[RHF_HCORE] = Dict()

    guess = "hcore"
    contraction_mode_BLAS = "BLAS"
    static_load = "static"
    start_up_basis = "6-31G"
    start_up_aux_basis = "cc-pVDZ-JKFIT"

    for iter in 1:number_of_samples
        
        run_df_rhf(startup_file_path, start_up_basis, start_up_aux_basis, false, guess, contraction_mode_BLAS, static_load)
        do_named_run_dfrhf(test_results, iter, DF_RHF_BLAS, input_file_path, basis, aux_basis, guess, false, contraction_mode_BLAS, static_load)

        run_rhf(startup_file_path, start_up_basis, guess, static_load)
        do_named_run_rhf(test_results, iter, RHF_HCORE, input_file_path, basis, guess, static_load)
  
        run_df_rhf(startup_file_path, start_up_basis, start_up_aux_basis, true, guess, contraction_mode_BLAS, static_load)
        do_named_run_dfrhf(test_results, iter, DF_GUESS, input_file_path, basis, aux_basis, guess, true, contraction_mode_BLAS, static_load)
       
    end

    serialize(results_file_output, test_results)
end

function get_file_paths(inputs_dir)
    S22_3_directory = joinpath(@__DIR__, inputs_dir)
    input_file_paths = readdir(S22_3_directory)
    input_file_paths .= S22_3_directory .* input_file_paths
    return input_file_paths 
end

function main(args)
    start_index = -1
    files_to_run = -1 
    println(args)
    if length(args) > 0
        start_index = parse(Int, args[1])
        files_to_run = parse(Int, args[2])
        println("running file $(start_index)-$(start_index+files_to_run)")
    else
        println("running all files")
    end
    


    println(gethostname())
    println("Testing the following JuliaChem Version")
    Pkg.status("JuliaChem")
    
    println("Threads $(Threads.nthreads())")
    println("BLAS Threads $(BLAS.get_num_threads())")
    println(BLAS.get_config())
    number_of_samples = 3

    inputs_dir = "../S22_3/6-311++G_2d_2p/"
    startup_file_path = "../start_up.json"
    startup_df_file_path = "../start_up_df.json"

    startup_file_path = joinpath(@__DIR__, startup_file_path)
    startup_df_file_path = joinpath(@__DIR__, startup_df_file_path)
    input_file_paths = get_file_paths(inputs_dir)

    JuliaChem.initialize()
    nranks = MPI.Comm_size(MPI.COMM_WORLD)
    rank = MPI.Comm_rank(MPI.COMM_WORLD)
    MPI.Barrier(MPI.COMM_WORLD)

    # sleep(.5*rank)
    println("Rank $rank: Host: $(gethostname()) CPUs:  $(sort(getcpuids()))")


    found_start_file = false
    input_files_to_run = input_file_paths[1:end]

    if start_index > 0
        input_files_to_run = input_file_paths[start_index:start_index+files_to_run]
    end
    println(input_files_to_run)
    for file in input_files_to_run
        file_name = split(file, "/")[end]
        file_name = split(file_name, ".")[1]
        run_test(file, joinpath(@__DIR__, "results/$(file_name)_results.data"), number_of_samples,"6-311++G(2d,2p)", "aug-cc-pVTZ-JKFIT", startup_file_path)
    end

    JuliaChem.finalize()
end
main(ARGS)


# function test_blas()
#     println("Threads $(Threads.nthreads())")
#     println("BLAS Threads $(BLAS.get_num_threads())")
#     println(BLAS.get_config())
#     μμ = 800
#     νν = 800
#     AA = 4000
#     two_center_integrals = Base.rand(Float64, AA,AA)
#     three_center_integrals = Base.rand(Float64, μμ,νν,AA)
#     D = zeros(Float64, μμ,νν,AA)
#     println("arrays allocated")
#     @btime BLAS.gemm!('N', 'T', 1.0, $(reshape(three_center_integrals, (μμ*νν,AA))), $(two_center_integrals), 0.0, $(reshape(D, (μμ*νν,AA))))
  
#     D = reshape(D, (μμ, νν,AA))
#     println("done")

# end

# test_blas()