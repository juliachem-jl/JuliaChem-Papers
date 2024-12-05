include("../../../../example_scripts/jc_timings_read.jl") # JuliaChem/example_scripts/jc_timings_read.jl

using HDF5

function main(path_to_outputs)
    for run_folder_path in full_folder_paths
        files = readdir(run_folder_path)
        full_file_paths = [joinpath(run_folder_path, file) for file in files]

        run_name = split(run_folder_path, "/")[end]
        input_gpu_fock_averages = []
        input_exchange_averages = []
        input_W_averages = []
        for file_path in full_file_paths
            run_level_data, timings, scf_options, scf_options_user, non_timing_data = jc_timings_read(file_path)
            total_fock_values = []
            copy_values = []
            exchange_values = []
            W_values = []
            for key_index in axes(timings, 1)
                if occursin(JCTC.fock_time, timings[key_index,1]) && !occursin("-1", timings[key_index,1])
                    push!(total_fock_values, parse(Float64, timings[key_index,2]))
                end
            end
        end
    end

end

# path = ARGS[1]

main("/pscratch/sd/j/jhayes1/source/JuliaChem.jl/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/0.4.3/S22_3/perlmutter")