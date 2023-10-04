include("../benchmark.jl")
using Serialization
using Pkg

function run_test(input_file_path:: String, results_file_output::String, number_of_samples::Int, basis, aux_basis, startup_file_path)
    println("Running RHF vs DF-RHF vs DF guess RHF test: $input_file_path")
    # run to compile ignore timings for these
    test_results = Dict()
    
    DF_RHF_BLAS = "DF_RHF_BLAS"
    DF_RHF_GPU = "DF_RHF_GPU"
    RHF_HCORE = "RHF_HCORE"

    test_results[DF_RHF_BLAS] = Dict()
    test_results[DF_RHF_GPU] = Dict()
    test_results[RHF_HCORE] = Dict()

    guess = "hcore"
    contraction_mode_BLAS = "BLAS"
    contraction_mode_GPU = "GPU"
    static_load = "static"
    start_up_basis = "6-31G"
    start_up_aux_basis = "cc-pVDZ-JKFIT"

    for iter in 1:number_of_samples
        run_df_rhf(startup_file_path, start_up_basis, start_up_aux_basis, false, guess, contraction_mode_BLAS, static_load)
        do_named_run_dfrhf(test_results, iter, DF_RHF_BLAS, input_file_path, basis, aux_basis, guess, false, contraction_mode_BLAS, static_load)
       
        run_df_rhf(startup_file_path, start_up_basis, start_up_aux_basis, false, guess, contraction_mode_GPU, static_load)
        do_named_run_dfrhf(test_results, iter, DF_RHF_BLAS, input_file_path, basis, aux_basis, guess, false, contraction_mode_GPU, static_load)
       
        run_rhf(startup_file_path, start_up_basis, guess, static_load)
        do_named_run_rhf(test_results, iter, RHF_HCORE, input_file_path, basis, guess, static_load)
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
    println("Testing the following JuliaChem Version")
    Pkg.status("JuliaChem")

    number_of_samples = 3

    inputs_dir = "../S22_3/6-311++G_2d_2p/"
    startup_file_path = "../start_up.json"
    startup_df_file_path = "../start_up_df.json"

    startup_file_path = joinpath(@__DIR__, startup_file_path)
    startup_df_file_path = joinpath(@__DIR__, startup_df_file_path)

    input_file_paths = get_file_paths(inputs_dir)

    println(input_file_paths)

    JuliaChem.initialize()
    found_start_file = false
    for file in input_file_paths[10:12]
        file_name = split(file, "/")[end]
        file_name = split(file_name, ".")[1]
        run_test(file, joinpath(@__DIR__, "results/$(file_name)_results.data"), number_of_samples,"6-311++G(2d,2p)", "aug-cc-pVTZ-JKFIT", startup_file_path)
    end

    JuliaChem.finalize()
end

main()
