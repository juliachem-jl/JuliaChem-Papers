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


function run_s22_test_BLAS_VS_TensorOp(inputs_dir, s22_number, output_file_path, number_of_samples)
    #== select input files ==#
    S22_directory = joinpath(@__DIR__, inputs_dir)
    inputs = readdir(S22_directory)
    inputs .= S22_directory .* inputs

    input = inputs[s22_number]
    
   
    # run_test(input, output_file_path, number_of_samples, s22_number, "6-311++G(2d,2p)", "aug-cc-pVTZ-JKFIT")
    run_test(input, output_file_path, number_of_samples, s22_number, "6-31G", "cc-pVDZ-JKFIT")

end

function run_test(input_file_path:: String, results_file_output::String, number_of_samples::Int, s22_number, basis, aux_basis)
    println("Running RHF vs DF-RHF vs DF guess RHF test: $input_file_path")
    # run to compile ignore timings for these
    test_results = Dict()
    
    DF_RHF_BLAS = "DF_RHF_BLAS"
    DF_RHF_TENOP = "DF_RHF_TENOP"
    DF_RHF_GPU = "DF_RHF_GPU"
    RHF_HCORE = "RHF_HCORE"
    RHF_DF_GUESS = "RHF_DF_GUESS"

    test_results[DF_RHF_BLAS] = Dict()
    test_results[DF_RHF_TENOP] = Dict()
    test_results[RHF_HCORE] = Dict()
    test_results[DF_RHF_GPU] = Dict()
    test_results[RHF_DF_GUESS] = Dict()

    println("doing s22 = $s22_number")
    #throw away runs 

    guess = "hcore"
    contraction_mode_TO = "TensorOperations"
    contraction_mode_BLAS = "BLAS"
    contraction_mode_GPU = "GPU"
    load = "static"
    start_up_basis = "6-31G"
    start_up_aux_basis = "cc-pVTZ-JKFIT"
    small_compile_run_input_file = joinpath(@__DIR__, "../start_up.json")
    
    
    for iter in 1:number_of_samples

        #DF Guess
        run_df_rhf(small_compile_run_input_file, start_up_basis ,start_up_aux_basis, true, guess, contraction_mode_TO, load)
        do_named_run_dfrhf(test_results, iter, RHF_DF_GUESS, input_file_path, basis, aux_basis, guess, true, contraction_mode_TO, load)

        #RHF
        run_rhf(small_compile_run_input_file, start_up_basis, guess, load)
        do_named_run_rhf(test_results, iter, RHF_HCORE, input_file_path, basis, guess, load)

        #GPU
        run_df_rhf(small_compile_run_input_file, start_up_basis ,start_up_aux_basis, false, guess, contraction_mode_GPU, load)
        do_named_run_dfrhf(test_results, iter, DF_RHF_GPU, input_file_path, basis, aux_basis, guess, false, contraction_mode_GPU, load)

        #TensorOperations
        run_df_rhf(small_compile_run_input_file, start_up_basis ,start_up_aux_basis, false, guess, contraction_mode_TO, load)
        do_named_run_dfrhf(test_results, iter, DF_RHF_TENOP, input_file_path, basis, aux_basis, guess, false, contraction_mode_TO, load)

        #BLAS
        run_df_rhf(small_compile_run_input_file, start_up_basis ,start_up_aux_basis, false, guess, contraction_mode_BLAS, load)
        do_named_run_dfrhf(test_results, iter, DF_RHF_BLAS, input_file_path, basis, aux_basis, guess, false, contraction_mode_BLAS, load)
       
    end

    serialize(results_file_output, test_results)
end
function main(args)
    start_index = 1
    end_index = 22 
    println(args)
    if length(args) > 0
        start_index = parse(Int, args[1])
        end_index = parse(Int, args[2])
        println("running file $(start_index)-$(end_index)")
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
    inputs_dir = "../S22/"

    JuliaChem.initialize()

    nranks = MPI.Comm_size(MPI.COMM_WORLD)
    rank = MPI.Comm_rank(MPI.COMM_WORLD)
    MPI.Barrier(MPI.COMM_WORLD)

    # sleep(.5*rank)
    println("Rank $rank: Host: $(gethostname()) CPUs:  $(sort(getcpuids()))")

    for s22_number in start_index:end_index
        output_file_path = "./results/S22_$(s22_number)_perlmutter.data"
        run_s22_test_BLAS_VS_TensorOp(inputs_dir, s22_number, output_file_path, number_of_samples)
    end
    JuliaChem.finalize()
end
main(ARGS)
