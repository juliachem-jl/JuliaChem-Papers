include("../../../../example_scripts/jc_timings_read.jl") # JuliaChem/example_scripts/jc_timings_read.jl
include("../Scripts/input_output_file_helper.jl")
using HDF5

function get_average_total_fock_times(path_to_outputs, is_gpu::Bool)
    total_fock_averages = Dict{String, Float64}()
    total_gpu_fock_averages = Dict{String, Float64}()
    total_fock_min = Dict{String, Float64}()
    total_fock_max = Dict{String, Float64}()
    total_gpu_fock_min = Dict{String, Float64}()
    total_gpu_fock_max = Dict{String, Float64}()
    #files at path 
    run_folders, full_folder_paths, full_folder_paths = get_output_folders(path_to_outputs)
    for run_folder_path in full_folder_paths
        files = readdir(run_folder_path)
        full_file_paths = [joinpath(run_folder_path, file) for file in files]

        run_name = split(run_folder_path, "/")[end]
        input_fock_averages = []
        input_exchange_averages = []
        input_W_averages = []
        number_of_basis_functions = 0
        gpu_fock_averages= []

        for file_path in full_file_paths
            run_level_data, timings, scf_options, scf_options_user, non_timing_data = jc_timings_read(file_path)
            total_fock_values = []
            copy_values = []
            exchange_values = []
            W_values = []
            gpu_fock_values = []

            for key_index in axes(run_level_data, 1)
                if occursin(JCTC.n_basis_functions, run_level_data[key_index,1])
                    number_of_basis_functions = parse(Int, run_level_data[key_index,2])
                end    
            end


            for key_index in axes(timings, 1)
                if occursin(JCTC.fock_time, timings[key_index,1]) && !endswith(timings[key_index,1], "-1")
                    push!(total_fock_values, parse(Float64, timings[key_index,2]))
                end
            end

            for key_index in axes(timings, 1)
                if occursin("GPU", timings[key_index,1]) && occursin("fock_time-", timings[key_index,1]) && !endswith(timings[key_index,1], "-1")
                    push!(gpu_fock_values, parse(Float64, timings[key_index,2]))
                end
            end
            
            #get average of values
            average_time = sum(total_fock_values) / length(total_fock_values)
            min_time = minimum(total_fock_values)
            max_time = maximum(total_fock_values)

            push!(input_fock_averages, average_time)
            # push!(total_fock_min, min_time)
            # push!(total_fock_max, max_time)
            # push!(total_G)
            if length(gpu_fock_values) == 0
                average_gpu_fock_time = 0.0
            else
                average_gpu_fock_time = sum(gpu_fock_values) / length(gpu_fock_values)
                push!(gpu_fock_averages, average_gpu_fock_time)
            
            end
        end
        println("input_fock_averages: $input_fock_averages")
        println("gpu_fock_averages: $gpu_fock_averages")
        println("run_name: $run_name")
        println("number_of_basis_functions: $number_of_basis_functions")
        
        total_fock_averages["$(run_name) => $(number_of_basis_functions)"] = sum(input_fock_averages) / length(input_fock_averages)
        if is_gpu
            total_gpu_fock_averages["$(run_name) => $(number_of_basis_functions)"] = sum(gpu_fock_averages) / length(gpu_fock_averages)
        end
    end
    return total_fock_averages, total_gpu_fock_averages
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

function main(paths_to_outputs, is_gpu::Array{Bool,1})
   
    fock_averages = Array{Dict{String, Float64}}(undef, length(paths_to_outputs))
    gpu_averages = Array{Dict{String, Float64}}(undef, length(paths_to_outputs))    

    i = 1
    for path in paths_to_outputs
        println("path: $path")
        fock_average, gpu_average = get_average_total_fock_times(path, is_gpu[i])
        fock_averages[i] = fock_average
        gpu_averages[i] = gpu_average
        i+=1
    end

    println("GPU averages")
    for gpu_average in gpu_averages
        display(gpu_average)
    end

    println("fock averages")
    for fock_average in fock_averages
        display(fock_average)
    end
    total_fock_speedups = calculate_speedups(fock_averages)

    println("Fock Speedups: ")
    for speedup in total_fock_speedups
        display(speedup)
    end
end

# path1 =  "/pscratch/sd/j/jhayes1/source/JuliaChem.jl/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/0.4.3/1hsg/perlmutter/DF_RHF_screenedCPU"
# path2 =  "/pscratch/sd/j/jhayes1/source/JuliaChem.jl/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/0.4.3/1hsg/perlmutter/DF_RHF_screenedCPU_no_sym"
# main([path1, path2])

path1="/pscratch/sd/j/jhayes1/source/JuliaChem.jl/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/0.4.4/S22_3/Perlmutter/DF_RHF_denseCPU_gpunode"
path2="/pscratch/sd/j/jhayes1/source/JuliaChem.jl/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/0.4.4/S22_3/Perlmutter/DF_RHF_screenedCPU_gpunode"

main([path1, path2], [false,false])