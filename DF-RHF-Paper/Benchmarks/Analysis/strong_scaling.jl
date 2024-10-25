include("../../../../example_scripts/jc_timings_read.jl") # JuliaChem/example_scripts/jc_timings_read.jl

using HDF5

function get_average_total_fock_times(path_to_outputs)
    total_fock_averages = Dict{String, Float64}()
    exchange_averages = Dict{String, Float64}()
    W_averages = Dict{String, Float64}()
    #files at path 
    #all folders at path_to_outputs
    run_folders = readdir(path_to_outputs)
    #all folders full path 
    full_folder_paths = [joinpath(path_to_outputs, folder) for folder in run_folders]
    #remove if not a directory
    full_folder_paths = [folder for folder in full_folder_paths if isdir(folder)]

    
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
                if occursin(JCTC.total_fock_gpu_time, timings[key_index,1]) && !occursin("-1", timings[key_index,1])
                    push!(total_fock_values, parse(Float64, timings[key_index,2]))
                end

                if occursin(JCTC.fock_gpu_cpu_copy_reduce_time, timings[key_index,1]) && !occursin("-1", timings[key_index,1])
                    push!(copy_values, parse(Float64, timings[key_index,2]))
                end

                if occursin(JCTC.K_time, timings[key_index,1]) && !occursin("-1", timings[key_index,1])
                    push!(exchange_values, parse(Float64, timings[key_index,2]))
                end

                if occursin(JCTC.W_time, timings[key_index,1]) && !occursin("-1", timings[key_index,1])
                    push!(W_values, parse(Float64, timings[key_index,2]))
                end
            end
            
            #get average of values
            average_time = (sum(total_fock_values) .+ sum(copy_values)) / length(total_fock_values)
            exchange_average_time = sum(exchange_values) / length(exchange_values)
            W_average_time = sum(W_values) / length(W_values)
            
            push!(input_gpu_fock_averages, average_time)
            push!(input_exchange_averages, exchange_average_time)
            push!(input_W_averages, W_average_time)
        end
        total_fock_averages[run_name] = sum(input_gpu_fock_averages) / length(input_gpu_fock_averages)
        exchange_averages[run_name] = sum(input_exchange_averages) / length(input_exchange_averages)
        W_averages[run_name] = sum(input_W_averages) / length(input_W_averages)
    end
    return total_fock_averages, exchange_averages, W_averages
end

function main(paths_to_outputs)
   
    gpu_fock_averages = Array{Dict{String, Float64}}(undef, length(paths_to_outputs))
    exchange_averages = Array{Dict{String, Float64}}(undef, length(paths_to_outputs))
    W_averages = Array{Dict{String, Float64}}(undef, length(paths_to_outputs))

    i = 1
    for path in paths_to_outputs
        println("path: $path")
        gpu_fock_average, exchange_average, W_average = get_average_total_fock_times(path)
        println("gpu_fock_average: ")
        display(gpu_fock_average)
        println("exchange_average: ")
        display(exchange_average)
        println("W_average: ")
        display(W_average)

        gpu_fock_averages[i] = gpu_fock_average
        exchange_averages[i] = exchange_average
        W_averages[i] = W_average
        i+=1
    end

    total_gpu_fock_speedups = calculate_speedups(gpu_fock_averages)
    exchange_speedups = calculate_speedups(exchange_averages)
    W_speedups = calculate_speedups(W_averages)

    println("Fock Speedups: ")
    for speedup in total_gpu_fock_speedups
        display(speedup)
    end

    println("Exchange Speedups: ")
    for speedup in exchange_speedups
        display(speedup)
    end

    println("W Speedups: ")
    for speedup in W_speedups
        display(speedup)
    end

end

function calculate_speedups(averages_list)
    speedups = Array{Dict{String, Float64}}(undef, length(averages_list)-1)
    i = 1
    for average_dict in averages_list[2:end]
        speedups[i] = Dict{String, Float64}()
        for (key, value) in average_dict
            speedup = averages_list[1][key] / value 
            speedups[i][key] = speedup
        end
        i += 1
    end
    return speedups
end

gpu_1_path = "/pscratch/sd/j/jhayes1/source/JuliaChem.jl_working/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/0.4.1/polyglycine/Perlmutter/DF_RHF_adaptive_GPU_1_rank_1GPU"
gpu_2_path = "/pscratch/sd/j/jhayes1/source/JuliaChem.jl_working/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/0.4.1/polyglycine/Perlmutter/DF_RHF_adaptive_GPU_1_rank_2GPU"
gpu_3_path = "/pscratch/sd/j/jhayes1/source/JuliaChem.jl_working/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/0.4.1/polyglycine/Perlmutter/DF_RHF_adaptive_GPU_1_rank_3GPU"
gpu_4_path = "/pscratch/sd/j/jhayes1/source/JuliaChem.jl_working/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/0.4.1/polyglycine/Perlmutter/DF_RHF_adaptive_GPU_1_rank_4GPU"

# gpu_1_path = "/pscratch/sd/j/jhayes1/source/JuliaChem.jl_working/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/0.4.1/polyglycine/Perlmutter/cc-pvdz/DF_RHF_adaptive_GPU_1_rank_1GPU"
# gpu_2_path = "/pscratch/sd/j/jhayes1/source/JuliaChem.jl_working/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/0.4.1/polyglycine/Perlmutter/cc-pvdz/DF_RHF_adaptive_GPU_1_rank_2GPU"
# gpu_3_path = "/pscratch/sd/j/jhayes1/source/JuliaChem.jl_working/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/0.4.1/polyglycine/Perlmutter/cc-pvdz/DF_RHF_adaptive_GPU_1_rank_3GPU"
# gpu_4_path = "/pscratch/sd/j/jhayes1/source/JuliaChem.jl_working/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/0.4.1/polyglycine/Perlmutter/cc-pvdz/DF_RHF_adaptive_GPU_1_rank_4GPU"


main([gpu_1_path, gpu_2_path, gpu_3_path, gpu_4_path])
