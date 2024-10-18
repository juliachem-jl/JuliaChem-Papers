using Serialization
using JuliaChem
using JuliaChem.Shared

RHF_DYNAMIC_KEY = "RHF_DYNAMIC"
DF_RHF_SCREENED_KEY = "DF_RHF_SCREENED"
RHF_DF_GUESS_KEY = "RHF_DF_GUESS"

struct RunResult
    run_count::Dict{String,Dict{String,Int64}}
    average_iter_time::Dict{String,Dict{String,Float64}}
    average_iter_time_without_first::Dict{String,Dict{String,Float64}}
    fock_build_avg_times::Dict{String,Dict{String,Float64}}
    fock_build_avg_times_without_first::Dict{String,Dict{String,Float64}}
    average_speedup::Dict{String,Float64}
    basis_function_count::Dict{String,Int64}
    energy::Dict{String,Dict{String,Float64}}
    delta_E::Dict{String,Float64}

end

function create_run_result()
    return RunResult(Dict{String,Dict{String,Int64}}(),
        Dict{String,Dict{String,Float64}}(),
        Dict{String,Dict{String,Float64}}(),
        Dict{String,Dict{String,Float64}}(),
        Dict{String,Dict{String,Float64}}(),
        Dict{String,Float64}(),
        Dict{String,Int64}(),
        Dict{String,Float64}(),
        Dict{String,Float64}())
end

function load_run_result_data(file_path::String)
    data = nothing
    open(file_path, "r") do io
        data = deserialize(io)
    end
    return data
end

function get_file_paths(inputs_dir)
    directory = joinpath(@__DIR__, inputs_dir)
    input_file_paths = readdir(directory)
    input_file_paths .= joinpath.(directory, input_file_paths)
    return input_file_paths
end

function get_average_iteration_times(iteration_times::Dict{String,Float64})
    total = 0.0
    iteration_count = 0

    total_without_first = 0.0

    for (key, value) in iteration_times
        #try parse key as int 
        parsed_key = tryparse(Int, key)
        if isnothing(parsed_key)
            continue
        end
        iteration_count += 1
        total += value
    end

    first_iteration_time = iteration_times["1"]
    total_without_first = total - first_iteration_time

    average = total / iteration_count
    average_without_first = total_without_first / (iteration_count - 1)

    return average, average_without_first, iteration_count

end

function plot_s22_3(run_path::String)
    results_path = joinpath(run_path, "results")

    results_file_paths = get_file_paths(results_path)

    run_result = create_run_result()
    run_key_count = run_result.run_count
    run_average_iter_time = run_result.average_iter_time
    run_average_iter_time_without_first = run_result.average_iter_time_without_first
    run_fock_build_times = run_result.fock_build_avg_times
    run_fock_build_times_without_first = run_result.fock_build_avg_times_without_first
    average_speedup = run_result.average_speedup
    basis_function_counts = run_result.basis_function_count
    energies = run_result.energy
    delta_E = run_result.delta_E

    for file_path in results_file_paths
        file_name = basename(file_path)
        without_extension = split(file_name, ".")[1]
        run_key = split(without_extension, "__")[1]

        if !haskey(run_key_count, run_key)
            run_key_count[run_key] = Dict{String,Int64}()
            run_average_iter_time[run_key] = Dict{String,Float64}()
            run_average_iter_time_without_first[run_key] = Dict{String,Float64}()
            run_fock_build_times[run_key] = Dict{String,Float64}()
            run_fock_build_times_without_first[run_key] = Dict{String,Float64}()
            energies[run_key] = Dict{String,Float64}()
            delta_E = Dict{String,Float64}()

        end


        run_type = split(without_extension, "__")[2]
        run_type = split(run_type, "-")[1]

        if !haskey(run_key_count[run_key], run_type)
            run_key_count[run_key][run_type] = 1
            run_average_iter_time[run_key][run_type] = 0.0
            run_average_iter_time_without_first[run_key][run_type] = 0.0
            run_fock_build_times[run_key][run_type] = 0.0
            run_fock_build_times_without_first[run_key][run_type] = 0.0
            energies[run_key][run_type] = 0

        else
            run_key_count[run_key][run_type] += 1
        end



        results = load_run_result_data(file_path)

        # display(run_key_count)
        # println(results)
        # println("energy")
        # println(results["Energy"])
        # println("timings")
        # println(results["Timings"])
        # println("converged")
        # println(results["Converged"])
        # println("options")
        # println(results["Options"])



        average, average_without_first, count = get_average_iteration_times(results["Timings"].iteration_times)

        run_average_iter_time[run_key][run_type] += average
        run_average_iter_time_without_first[run_key][run_type] += average_without_first

        fock_build_avg, fock_build_avg_without_first, fock_build_count = get_average_iteration_times(results["Timings"].fock_build_times)

        run_fock_build_times[run_key][run_type] += fock_build_avg
        run_fock_build_times_without_first[run_key][run_type] += fock_build_avg_without_first

        basis_function_counts[run_key] = results["Timings"].other_timings["basis_function_count"]
        energies[run_key][run_type] = results["Energy"]
    end

    for (run_key, run_types) in run_key_count
        for (run_type, run_count) in run_types
            run_average_iter_time[run_key][run_type] /= run_count
            run_average_iter_time_without_first[run_key][run_type] /= run_count
            run_fock_build_times[run_key][run_type] /= run_count
            run_fock_build_times_without_first[run_key][run_type] /= run_count
        end
        rhf_avg = run_average_iter_time[run_key][RHF_DYNAMIC_KEY]
        df_rhf_avg = run_average_iter_time[run_key][DF_RHF_SCREENED_KEY]

        fock_build_avg = run_fock_build_times[run_key][RHF_DYNAMIC_KEY]
        df_fock_build_avg = run_fock_build_times[run_key][DF_RHF_SCREENED_KEY]

        speedup = rhf_avg / df_rhf_avg
        average_speedup[run_key] = speedup
        delta_E[run_key] = abs(energies[run_key][RHF_DYNAMIC_KEY] - energies[run_key][DF_RHF_SCREENED_KEY])
    end

    display(average_speedup)
    display(basis_function_counts)
    println("delta E")
    display(delta_E)
end

path = "/home/jackson/source/JuliaChem.jl/JuliaChem-Papers/DF-RHF-Paper/SingleNode_JLSE_S22_3_RHF_vs_ScreenedDF"
plot_s22_3(path)