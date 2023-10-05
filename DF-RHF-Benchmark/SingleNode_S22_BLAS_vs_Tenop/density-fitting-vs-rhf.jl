include("../benchmark.jl")
using Serialization
using Pkg

function run_files(inputs_dir, s22_number, output_file_path, number_of_samples)
    #== select input files ==#
    S22_directory = joinpath(@__DIR__, inputs_dir)
    inputs = readdir(S22_directory)
    inputs .= S22_directory .* inputs

    input = inputs[s22_number]
    
   
    run_files(input, output_file_path, number_of_samples, s22_number, "6-311++G(2d,2p)", "aug-cc-pVTZ-JKFIT")

end

function run_files(input_file_path:: String, results_file_output::String, number_of_samples::Int, s22_number, basis, aux_basis)
    println("Running RHF vs DF-RHF vs DF guess RHF test: $input_file_path")
    # run to compile ignore timings for these
    test_results = Dict()

    RHF_HCORE_STATIC = "RHF_HCORE_STATIC"
    DF_RHF_BLAS_STATIC = "DF_RHF_BLAS_STATIC"
    DF_RHF_TENOP_STATIC = "DF_RHF_TENOP_STATIC"


    test_results[RHF_HCORE_STATIC] = Dict()
    test_results[DF_RHF_BLAS_STATIC] = Dict()
    test_results[DF_RHF_TENOP_STATIC] = Dict()

    println("doing s22 = $s22_number")
    #throw away runs 

    guess = "hcore"
    contraction_mode_BLAS = "BLAS"
    contraction_mode_TensorOperations = "TensorOperations"
    dynamic_load = "dynamic"
    static_load = "static"
    start_up_basis = "6-31G"
    start_up_aux_basis = "cc-pVDZ-JKFIT"
    small_compile_run_input_file = joinpath(@__DIR__, "../start_up.json")
    
    
    for iter in 1:number_of_samples
    
        #STATIC

         #RHF
         run_rhf(small_compile_run_input_file, start_up_basis, guess, static_load)
         do_named_run_rhf(test_results, iter, RHF_HCORE_STATIC, input_file_path, basis, guess, static_load)
                
         #DF RHF BLAS
         run_df_rhf(small_compile_run_input_file, start_up_basis ,start_up_aux_basis, false, guess, contraction_mode_BLAS, static_load)
         do_named_run_dfrhf(test_results, iter, DF_RHF_BLAS_STATIC, input_file_path, basis, aux_basis, guess, false, contraction_mode_BLAS, static_load)
        
         #DF RHF TENOP
         run_df_rhf(small_compile_run_input_file, start_up_basis ,start_up_aux_basis, false, guess, contraction_mode_TensorOperations, static_load)
         do_named_run_dfrhf(test_results, iter, DF_RHF_TENOP_STATIC, input_file_path, basis, aux_basis, guess, false, contraction_mode_TensorOperations, static_load)
        
    end

    serialize(results_file_output, test_results)
end

function main()
    println("Testing the following JuliaChem Version")
    Pkg.status("JuliaChem")

    number_of_samples = 5
    inputs_dir = joinpath(@__DIR__, "../S22/")

    JuliaChem.initialize()

    for s22_number in 13:22
        output_file_path = joinpath(@__DIR__, "results/S22_BLASvTensor_22_$(s22_number).data")
        run_files(inputs_dir, s22_number, output_file_path, number_of_samples)
    end
    JuliaChem.finalize()
end

main()

