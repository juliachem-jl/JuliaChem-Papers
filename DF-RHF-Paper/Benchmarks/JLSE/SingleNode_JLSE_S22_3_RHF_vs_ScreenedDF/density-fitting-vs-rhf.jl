using MKL
import JuliaChem
import Test
using JuliaChem.Shared
using MPI
using LinearAlgebra
using Base.Threads
using ThreadPinning
using Dates 
using Pkg
# using HDF5
using Serialization
include("../benchmark.jl")


# function main()
#     path = "/home/ac.jhayes/source/JuliaChem.jl/JuliaChem-Papers/DF-RHF-Benchmark/S22/01_MP2.json"
#     basis = "6-311++G(2d,2p)"
#     aux_basis = "aug-cc-pVTZ-JKFIT"
#     full_rhf(path)
# end

# JuliaChem.initialize()

# ENV["MKL_DYNAMIC"] = false
# BLAS.set_num_threads(28)
# ThreadPinning.pinthreads(0:55)

# main()

# JuliaChem.finalize()

function run_test(input_file_path:: String, results_file_output::String, number_of_samples::Int, basis, aux_basis, startup_file_path)
    rank = MPI.Comm_rank(MPI.COMM_WORLD)
    println("Running RHF DYNAMIC vs DF-RHF Screened vs DF guess (screened) RHF test: $input_file_path")
    # run to compile ignore timings for these
    test_results = Dict()

    parent_folder_of_results = join(split(results_file_output, "/")[1:end-1], "/")
    println("parent_folder_of_results: $parent_folder_of_results")
    file_name = split(input_file_path, "/")[end]
    file_name = split(file_name, ".")[1]
    
    DF_RHF_SCREENED = "DF_RHF_SCREENED"
    RHF_DYNAMIC = "RHF_DYNAMIC"
    DF_GUESS = "RHF_DF_GUESS" # also use screened algorithm 

    test_results[DF_RHF_SCREENED] = Dict()
    test_results[DF_GUESS] = Dict()
    test_results[RHF_DYNAMIC] = Dict()

    guess = "hcore"
    contraction_mode_dense = "screened"
    load = "dynamic"
    start_up_basis = "6-31G"
    start_up_aux_basis = "cc-pVDZ-JKFIT"

    run_df_rhf(startup_file_path, start_up_basis, start_up_aux_basis, false, guess, contraction_mode_dense, load)
    run_rhf(startup_file_path, start_up_basis, guess, load)
    run_df_rhf(startup_file_path, start_up_basis, start_up_aux_basis, true, guess, contraction_mode_dense, load)


    for iter in 1:number_of_samples
        println("starting sample $iter")
        results_DF_RHF_SCREENED = do_named_run_dfrhf(test_results, iter, DF_RHF_SCREENED, input_file_path, basis, aux_basis, guess, false, contraction_mode_dense, load)
        serialize_file_run(joinpath(parent_folder_of_results, "$(file_name)_DF_RHF_SCREENED-iter-$iter.data"), results_DF_RHF_SCREENED)

        results_rhf = do_named_run_rhf(test_results, iter, RHF_DYNAMIC, input_file_path, basis, guess, load)
        serialize_file_run(joinpath(parent_folder_of_results, "$(file_name)_RHF_DYNAMIC-iter-$iter.data"), results_rhf)
        
        results_DF_GUESS = do_named_run_dfrhf(test_results, iter, DF_GUESS, input_file_path, basis, aux_basis, guess, true, contraction_mode_dense, load)
        serialize_file_run(joinpath(parent_folder_of_results, "$(file_name)_RHF_DF_GUESS-iter-$iter.data"), results_DF_GUESS)
    
    end
    if rank == 0
        # serialize(results_file_output, test_results)
    end
end

function serialize_file_run(file_path::String, results)
    object_to_serialize = Dict()

    
    object_to_serialize["Energy"] = results[1]["Energy"]
    object_to_serialize["Timings"] = results[1]["Timings"]
    object_to_serialize["Converged"] = results[1]["Converged?"]
    object_to_serialize["Options"] = results[1]["Options"]


    open(file_path, "w") do io
        serialize(io, object_to_serialize)
    end
end

function get_file_paths(inputs_dir)
    directory = joinpath(@__DIR__, inputs_dir)
    input_file_paths = readdir(directory)
    input_file_paths .= directory .* input_file_paths
    return input_file_paths 
end

function main(args)


    println("Date of run: $(Dates.now())")

    start_index = -1
    files_to_run = -1 
    println("args")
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


ENV["MKL_DYNAMIC"] = false
BLAS.set_num_threads(28)
ThreadPinning.pinthreads(0:55)

main(ARGS)

println("DONE!!!")

