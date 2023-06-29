using Serialization
using StatsPlots 
using Random
using Plots.PlotMeasures
using Plots; Plots.pythonplot() 
using DataFrames 
using CSV

DF_RHF_BLAS = "DF_RHF_BLAS"
DF_RHF_TENOP = "DF_RHF_TENOP"
DF_RHF_GPU = "DF_RHF_GPU"
RHF_HCORE = "RHF_HCORE"

function get_result_run_energy(results, run_name)
    run = results[run_name]

    first_run_energy :: Float64 = run[1]["Energy"]
    for run_iteration_key in keys(run)
        if !isapprox(run[run_iteration_key]["Energy"], first_run_energy)
            println("ERROR: Energies are not the same for $(run_name)")
            println("Energy #$(run_iteration_key): $(run[run_iteration_key]["Energy"])")
            println("First Energy: $(first_run_energy)")
        end
    end
    return first_run_energy

end

function calculate_energy_ΔE(results, run_name1, run_name2)

    run_name1_energy = get_result_run_energy(results, run_name1)
    run_name2_energy = get_result_run_energy(results, run_name2)
    return run_name1_energy - run_name2_energy
end

function validate_results(directory)
    output_files = readdir(directory)
    output_file_paths = directory .* output_files

    sort!(output_file_paths)

    for output_file in output_file_paths
        if !occursin(".data", output_file)
            continue
        end
        println("displaying Results for $(output_file)")
        compare_results_for_file(output_file)
    end
end

function print_run_total_energies(run_name, run)
    iterations = collect(keys(run))
    run_energies = []
    for iteration in iterations
        push!(run_energies, run[iteration]["Energy"])
    end
    println("$(run_name) Energies: $(run_energies)")
end

function print_run_times(run_name, run)
    iterations = collect(keys(run))
    run_times = []
    for iteration in iterations
        push!(run_times, run[iteration]["Run_Time"])
    end
    println("$(run_name) Times: $(run_times)")
end

function print_run_iteration_counts(run_name, run)
    iterations = collect(keys(run))
    run_iteration_counts = []
    for iteration in iterations
        scf_iterations = run[iteration]["Iteration_Times"]
        push!(run_iteration_counts, length(scf_iterations))
    end
    println("$(run_name) Iteration Counts: $(run_iteration_counts)")
end

function fix_rhf_sad(results)

    bundled_results = results[RHF_SAD]
    println("$(collect(keys(bundled_results)))")
end

function compare_runs(results, run_name_1, run_name_2)
    println()
    println("-----------------------")
    ΔE = calculate_energy_ΔE(results, run_name_1, run_name_2)
    println("ΔE $(run_name_1) vs $(run_name_2): $ΔE")

    speedup = calculate_speedup(results, run_name_1, run_name_2)
    println("Speedup $(run_name_1) vs $(run_name_2): $speedup")

    run1_average_df_time, run_1_ave_first_iteration_df_time, run_1av_iteration_time =
     calculate_iteration_times(results, run_name_1)

    println("$(run_name_1) times: ")
    println("Average First Iteration Time : $(run1_average_df_time)")
    println("Average DF Iteration Time: $(run_1_ave_first_iteration_df_time)")
    println("Average RHF Iteration Time: $(run_1av_iteration_time)")

    run2_average_df_time, run_2_ave_first_iteration_df_time, run2_av_iteration_time =
     calculate_iteration_times(results, run_name_2)

    println("$(run_name_2) times: ")
    println("Average First Iteration Time : $(run2_average_df_time)")
    println("Average DF Iteration Time: $(run_2_ave_first_iteration_df_time)")
    println("Average RHF Iteration Time: $(run2_av_iteration_time)")
    println("-----------------------")
    println()

end

function compare_results_for_file(results_data_file_path)
    results = deserialize(results_data_file_path)
    all_keys = keys(results)
    tolerance = .001
    any_exceed_tolerance = false
    for key in keys(results)
        for key2 in all_keys
            if key != key2
                ΔE = calculate_energy_ΔE(results, key, key2)
                if ΔE > tolerance
                    println("ERROR ΔE for $key and $key2 on file $results_data_file_path > than tolerance $tolerance")
                    any_exceed_tolerance = true
                end
            end
        end
    end    
    if !any_exceed_tolerance 
        println("all ΔE tolereances met for $results_data_file_path")
    end
end

function calculate_iteration_times(results, run_name)
    run = results[run_name]
    
    df_iteration_times = 0.0
    first_iteration_df_time = 0.0
    rhf_iteration_time = 0.0

    number_of_first_iterations = 0
    number_of_iterations = 0
    number_of_rhf_iterations = 0

    run_iteration_keys = collect(keys(run))
    density_fitting = false
    for run_iteration in run_iteration_keys
        run_iteration = run[run_iteration]
        df_iterations_start = run_iteration["density_fitting_iteration_range_start"]
        df_iterations_end = run_iteration["density_fitting_iteration_range_end"]
        timings = run_iteration["Iteration_Times"]
        timings_keys = collect(keys(timings))
        density_fitting = df_iterations_start > 0
        for scf_iteration_key in timings_keys 
            iteration_index = tryparse(Int, scf_iteration_key)
            if isnothing(iteration_index) 
                continue
            end

            iteration_time = timings[scf_iteration_key]
            if density_fitting && iteration_index == df_iterations_start 
                first_iteration_df_time += iteration_time
                number_of_first_iterations += 1
            elseif density_fitting && iteration_index < df_iterations_end
                df_iteration_times += iteration_time
                number_of_iterations += 1
            else 
                rhf_iteration_time += iteration_time
                number_of_rhf_iterations += 1
            end
        end
        
    end   

    average_df_time = density_fitting ? df_iteration_times / number_of_iterations : 0.0
    av_first_iteration_df_time = density_fitting ? first_iteration_df_time / number_of_first_iterations : 0.0 
    rhf_average_iteration_time = rhf_iteration_time / number_of_rhf_iterations

    return average_df_time, av_first_iteration_df_time, rhf_average_iteration_time
end

function calculate_speedup(results, run_key1, run_key2)
    min_iterations_in_run1 = find_min_scf_convergence_iteration(results, run_key1)
    min_iterations_in_run2 = find_min_scf_convergence_iteration(results, run_key2)
    min_iterations_in_runs = min(min_iterations_in_run1,min_iterations_in_run2)

    average_runtime_1 = calculate_average_runtime_for_comparison(results, run_key1, min_iterations_in_runs)
    average_runtime_2 = calculate_average_runtime_for_comparison(results, run_key2, min_iterations_in_runs)
    speedup = average_runtime_1 / average_runtime_2
    return speedup, average_runtime_1, average_runtime_2
end

function find_min_scf_convergence_iteration(results, run_name)
    min_iterations = 10000
    for iteration in keys(results[run_name])
        number_of_iterations = length(results[run_name][iteration]["Iteration_Times"]) - 1 #-1 to account for the first iteration which is HCORE or SAD guess
        if number_of_iterations < min_iterations
            min_iterations = number_of_iterations
        end
    end
    return min_iterations
end

function calculate_average_runtime_for_comparison(results, run_name, number_of_iterations)
    run_iteration_keys = collect(keys(results[run_name]))
    total_run_time = 0.0
    iterations_in_average = 0
    for run_iteration in run_iteration_keys
        guess = results[run_name][run_iteration]["Keywords"]["scf"]["guess"]
        if guess == "df"
            guess = "hcore"
        end
        scf_iteration = 1
        total_scf_iterations = length(results[run_name][run_iteration]["Iteration_Times"]) - 1 
        total_run_time += results[run_name][run_iteration]["Iteration_Times"]["$guess"] # the guess belongs in the first iteration time
        while scf_iteration <= number_of_iterations && scf_iteration <= total_scf_iterations
            total_run_time += results[run_name][run_iteration]["Iteration_Times"]["$scf_iteration"]
            scf_iteration += 1
            iterations_in_average += 1
        end
    end
    average_runtime = total_run_time / iterations_in_average
    return average_runtime
end


function calculate_average_runtime(results, run_name)
    run_iteration_keys = collect(keys(results[run_name]))
    total_run_time = 0.0
    for iteration in run_iteration_keys
        total_run_time += results[run_name][iteration]["Run_Time"]
    end
    number_of_iterations = length(run_iteration_keys)
    average_runtime = total_run_time / number_of_iterations
    return average_runtime
end

function calculate_average_iteration(results, run_keys, scf_iteration)
    run_iteration_times = []
    i = 1
    for run_key in run_keys
        iteration_time = 0.0
        run_iteration_keys = collect(keys(results[run_key]))
        for iteration_key in run_iteration_keys
            iteration_time += results[run_key][iteration_key]["Iteration_Times"]["$scf_iteration"]
        end
        push!(run_iteration_times, iteration_time / length(run_iteration_keys))
    end
    
    return run_iteration_times
end

function calculate_scf_iteration_count(results, run_keys, number_of_samples)
    run_iteration_count = zeros(Int64, length(run_keys), number_of_samples)
    i = 1
    for run_key in run_keys
        for j in 1:number_of_samples
            iteration_count = length(results[run_key][j]["Iteration_Times"]) - 1 # remove hcore
            run_iteration_count[i, j] = iteration_count
        end
        i += 1
    end    
    return run_iteration_count
end

function calculate_df_scf_iteration_count(results, run_keys, number_of_samples)
    df_run_iteration_count = zeros(Int64, length(run_keys), number_of_samples)
    i = 1
    for run_key in run_keys
        for j in 1:number_of_samples
            df_end  = results[run_key][j]["density_fitting_iteration_range_end"]
            iteration_count = length(results[run_key][j]["Iteration_Times"])
            df_run_iteration_count[i, j] = iteration_count - df_end
        end
        i += 1
    end    
    return df_run_iteration_count
end




function get_runtimes(results, run_name)
    iteration_keys = collect(keys(results[run_name]))
    run_times = []
    for iteration in iteration_keys
        push!(run_times, results[run_name][iteration]["Run_Time"])
    end
    return run_times
end

function get_number_of_basis_functions(results, rhf_key, df_key)

    basis_count = results[rhf_key][1]["Basis_Count"]
    aux_basis_count = results[df_key][1]["Aux_Basis_Count"]
    return basis_count, aux_basis_count
end

function plot_s22_vs_rhf_hcore()
    original_avg_run_times = zeros(22)
    avg_run_times = zeros(22,3)

    run_names = [DF_RHF_HCORE, DF_GUESS_RHF_HCORE , DF_RHF_HCORE_TENOP]
    for i in 1:22
        results =  deserialize("./testoutputs/DF-VS-RHF_S22/df_vs_rhf_same_etol/$i.data")
        original_avg_run_times[i] = calculate_average_runtime(results, RHF_HCORE)
        avg_run_times[i,1] = calculate_average_runtime(results, DF_GUESS_RHF_HCORE)
        avg_run_times[i,2] = calculate_average_runtime(results, DF_RHF_HCORE)
        avg_run_times[i,3] = calculate_average_runtime(results, DF_RHF_HCORE_TENOP)
    end
    plot_s22_speedup_results(original_avg_run_times, RHF_HCORE, avg_run_times, run_names)
end

function plot_s22_speedup_results(original_run_times, original_run_name, run_times, run_time_names; title="", filename="")
    
    speedups = original_run_times ./ run_times
    number_of_groups = size(run_times)[2]
    number_of_files = size(run_times)[1]
    run_time_names_clean = replace.(run_time_names, "_" => " ")
    original_name_cleaned_up = replace(original_run_name, "_" => " ")
    groups = repeat(run_time_names_clean, inner=number_of_files)
    name = repeat(1:22, outer=number_of_groups)
    if title == ""
        title = "Speedups vs $(original_name_cleaned_up)"
    end
    bar_colors = reshape([:black, :green, :red, :blue, :orange, :purple], (1,6))
    groupedbar(name, speedups, group = groups, xlabel = "S22 Test", ylabel = "Speedup",
        title = "Speedups vs $(original_name_cleaned_up)",
        bar_width = .8,
        lw = 0, framestyle = :box,  legend = :topleft, color= bar_colors)
    hline!([1], line=(2, :dash, 1.0, [:black]), label="")
    plot!(size=(800,600))
    plot!(xticks= 1:length(speedups[:,1]))
    plot!(yticks= 1:2:12)
    plot!(xlim=(0.5,22.5))
    plot!(margin=20px)
    savefig("$(filename).png")
end 


function plot_df_scf_speedups(speedups, run_names, file_name_prefix, plot_title, xlabel)
    
    size_of_speedups_array = size(speedups)

    number_of_files = size_of_speedups_array[1]
    number_of_groups = size_of_speedups_array[2]
    
    max_speedup = max(ceil(Int64, maximum(speedups)), 1)
    min_speedup = floor(Int64, minimum(speedups))

    groups = repeat(run_names, inner=number_of_files)
    grouped_name = repeat(1:number_of_files, outer=number_of_groups)

    bar_colors = reshape([:blue, :gray, :green, :red, :orange, :purple], (1,6))
    groupedbar(grouped_name, speedups, group = groups, xlabel = xlabel, ylabel = "Speedup",
        bar_width = .8,
        lw = 0, framestyle = :box,  legend = :topleft, color= bar_colors)
    # plot!(size=(1000,600))
    plot!(xticks= 1:number_of_files)

    if plot_title == ""
        plot_title = "Density Fitting Speedups vs RHF"
    end
    plot!(title=plot_title)


    ytick_rankge = 1:1:2
    if max_speedup <= 1
        ytick_rankge = 0.0:max_speedup/10 :max_speedup
    elseif max_speedup < 10
        ytick_rankge = 1:1:max_speedup
    else
        y_limit = (div(max_speedup, 10)+1)* 10
        ytick_rankge = 1:max_speedup÷10:y_limit
    end

    println("ytick_range: $ytick_rankge")
    plot!(yticks= ytick_rankge)

    plot!(margin=30px)
    savefig("$(file_name_prefix)_DF_Speedup.png")

    data = DataFrame()
    data[:,"File Index"] = 1:1:number_of_files
    i = 1
    for name in run_names
        data[:,name] = speedups[:,i]
        i+= 1
    end
    CSV.write("$(file_name_prefix)_DF_Speedup.csv", data)

end

function plot_df_iteration_speedups(number_of_basis_functions, run_times, original_run_key, run_keys,run_names, file_name_prefix, plot_title)
    original_index = findfirst(x->x == original_run_key, run_keys)
    df_avg_run_times = run_times[:, 1:end .!= original_index]
    df_run_names = run_names[1:end .!= original_index]

    speedups = run_times[:,original_index] ./ df_avg_run_times
    max_speedup = max(ceil(Int64, maximum(speedups)), 1)
    min_speedup = floor(Int64, minimum(speedups))

    plot(grid=true,
        gridstyle=:solid,
        gridlinewidth=1.0,
        gridalpha=0.8,
        minorgrid=true,
        minorgridstyle=:dash,
        minorgridalpha=.5,
        minorgridlinewidth=.5,
        minorticks=4)
    plot!(size=(1000,600))

    for i in eachindex(df_run_names)
        plot!(number_of_basis_functions, speedups[:,i], seriestype=:scatter, label=df_run_names[i])
    end

    plot!(title=plot_title)

    max_basis_functions = maximum(number_of_basis_functions)
    x_limit = (div(max_basis_functions, 100)+1)* 100
    plot!(xticks= 0:100:x_limit)
    plot!(legend = :topleft)

    plot!(xlabel = "Number of Basis Functions")

    ytick_rankge = 1:1:2
    if max_speedup <= 1
        ytick_rankge = 0.0:max_speedup/10 :max_speedup
    elseif max_speedup < 10
        ytick_rankge = 1:1:max_speedup
    else
        y_limit = (div(max_speedup, 10)+1)* 10
        ytick_rankge = 0:max_speedup÷10:y_limit
    end
    plot!(xrange=(0,x_limit), yrange=(0,max_speedup))

    println("ytick_range: $ytick_rankge")
    plot!(yticks= ytick_rankge)
    plot!(ylabel= "Speedup")

    plot!(margin=30px)
    savefig("$(file_name_prefix)_DF_Speedup.png")
    Plots.svg("$(file_name_prefix)_DF_Speedup.svg")

    data = DataFrame()
    data[:,"File Index"] = 1:length(speedups[:,1])
    i = 1
    for name in df_run_names
        data[:,name] = speedups[:,i]
        i+= 1
    end
    CSV.write("$(file_name_prefix)_vs_Speedup.csv", data)

end


function plot_time_vs_basis_function(number_of_basis_functions, run_times, run_names, file_name_prefix, plot_title)


    plot(grid=true,
        gridstyle=:solid,
        gridlinewidth=1.0,
        gridalpha=0.8,
        minorgrid=true,
        minorgridstyle=:dash,
        minorgridalpha=.5,
        minorgridlinewidth=.5,
        minorticks=4)


        

    plot!(size=(1000,600))
    
    if plot_title == ""
        plot_title = "Density Fitting Speedups vs RHF"
    end
    plot!(title=plot_title)

    marker_shapes = [ :circle, :rect, :star5, :diamond, :cross, :xcross ]
    marker_colors = [ :blue, :green, :red, :black, :orange, :purple ]
    for i in eachindex(run_names)
        plot!(number_of_basis_functions, run_times[:,i], seriestype=:scatter,
         label=run_names[i], markershape=marker_shapes[i%6], markercolor=marker_colors[i%6],
         markerstrokewidth=0, markersize=5)
    end
    max_basis_functions = maximum(number_of_basis_functions)
    x_limit = (div(max_basis_functions, 100)+1)* 100
    plot!(xticks= 0:100:x_limit)
    plot!(xlabel = "Number of Basis Functions")
    plot!(legend = :topleft)
    max_run_time = maximum(run_times)
    max_run_time += max_run_time * .1
    ytick_rankge = 1:1:2
    if max_run_time <= 1
        ytick_rankge = 0.0:max_run_time/10 :max_run_time
    elseif max_run_time < 10
        ytick_rankge = 1:1:max_run_time
    else
        y_limit = (div(max_run_time, 10)+1)* 10
        ytick_rankge = 0:max_run_time÷10:y_limit
    end
    plot!(xrange=(0,x_limit), yrange=(0,max_run_time))

    println("ytick_range: $ytick_rankge")
    plot!(yticks= ytick_rankge)
    plot!(ylabel= "Time (s)")

    plot!(margin=30px)
    file_name = "$(file_name_prefix)_vs_basis_count"
    savefig("$(file_name).png")

    data = DataFrame()
    data[:,"File Index"] = 1:length(run_times[:,1])
    data[:,"Basis Count"] = number_of_basis_functions
    i = 1
    for name in run_names
        data[:,name] = run_times[:,i]
        i+= 1
    end
    CSV.write("$(file_name).csv", data)

end


function get_data_frame_for_avg_run_time(avg_run_times, run_names)
    data = DataFrame()
    data[:,"File Index"] = 1:length(avg_run_times[:,1])
    i = 1
    for name in run_names
        data[:,name] = avg_run_times[:,i]
        i+= 1
    end
    return data
end

function create_avg_runtime_csv(avg_run_times, run_names, file_name_prefix)
    data = get_data_frame_for_avg_run_time(avg_run_times, run_names)
    CSV.write("$(file_name_prefix)_avg.csv", data)
end
function create_avg_iteration_csv(avg_run_times, run_names, file_name_prefix)
    data = get_data_frame_for_avg_run_time(avg_run_times, run_names)
    CSV.write("$(file_name_prefix)_avg_iteration_time.csv", data)
end

function create_iteration_time_csv(avg_iteration_times, run_names, file_name_prefix, iteration)
    data = get_data_frame_for_avg_run_time(avg_iteration_times, run_names)
    CSV.write("$(file_name_prefix)_avg_iteration_$(iteration).csv", data)
end

function create_basis_count_csv(number_of_basis_functions, number_of_aux_basis_functions, file_name_prefix)
    data = DataFrame()
    data[:,"File Index"] = 1:length(number_of_basis_functions)
    data[:,"Basis Count"] = number_of_basis_functions
    data[:,"Aux Basis Count"] = number_of_aux_basis_functions
    CSV.write("$(file_name_prefix)_basis_func_count.csv", data)
end

function create_df_guess_speedup_csv(guess_speedups, result_file_prefix)
    data = DataFrame()
    data[:,"File Index"] = 1:length(guess_speedups)
    data[:,"Speedup"] = guess_speedups

    
    CSV.write("$(result_file_prefix)_df_guess_speedup.csv", data)
end

function create_speedup_csv(original_run_key, original_run_name, avg_run_times, run_names, file_name_prefix)
    original_index = findfirst(x->x == original_run_key, run_keys)
    original_avg_run_times = avg_run_times[:,original_index]

    data = DataFrame()
    data[:,"File Index"] = 1:length(original_avg_run_times)
    i = 1
    for name in run_names
        data[:, name] = round.(original_avg_run_times ./ avg_run_times[:,i], digits=2)
        i+= 1
    end
    CSV.write("$(file_name_prefix)_speedup.csv", data)
end

function create_Δ_E_csv(original_run_key, original_run_name, energies, run_keys, run_names, file_name_prefix)
    original_index = findfirst(x->x == original_run_key, run_keys) 
    original_energies = energies[:,original_index]
    data = DataFrame()
    data[:,"File Index"] = 1:length(original_energies)
    data[:,"$original_run_name Energy"] = original_energies
    i=1
    for run_key in run_keys
        if run_key != original_run_key
            data[:, "ΔE $(run_names[i])"] = original_energies .- energies[:,i]
        end        
        i+=1
    end
    CSV.write("$(file_name_prefix)_DeltaE.csv", data)
end

function create_iteration_count_csv(scf_iteration_count, run_names, file_name_prefix)
    data = DataFrame()
    for sample_index in 1:size(scf_iteration_count)[3]
        i=1
        data[:,"File Index"] = 1:size(scf_iteration_count)[1]
        for run_name in run_names
            data[:, run_name] = scf_iteration_count[:,i, sample_index]
            i+=1
        end
        
        CSV.write("$(file_name_prefix)_scf_iteration_count_run_$(sample_index).csv", data)
    end
end

function create_run_time_csv(run_times, run_keys, run_names, file_name_prefix)
    data = DataFrame()

    i=1
    for run_key in run_keys
        data[:, "$(run_names[i])"] = run_times[i,:]
        i+=1
    end
    CSV.write("$(file_name_prefix)_runtimes.csv", data)

end





function process_and_plot_results(run_keys, run_names, run_file_paths,
         rhf_run_key, rhf_run_name, df_run_key, result_file_prefix, number_of_samples,
          scf_speedup_title, test_set_name, n_threads = 0, n_gpu = 0, df_guess_key = "RHF_DF_GUESS")

    number_of_run_types = length(run_keys)
    number_of_files = length(run_file_paths)

    avg_run_times = zeros(number_of_files,number_of_run_types)
    avg_iteration_time = zeros(number_of_files, number_of_run_types) #average of all iterations
    avg_iteration_one_times = zeros(number_of_files,number_of_run_types)
    avg_iteration_two_times = zeros(number_of_files,number_of_run_types)
    scf_iteration_count = zeros(number_of_files,number_of_run_types, number_of_samples)
    df_iteration_count = zeros(number_of_files,number_of_run_types, number_of_samples)
    energies = zeros(number_of_files,number_of_run_types)
    number_of_basis_functions = zeros(Int64, number_of_files)
    number_of_aux_basis_functions = zeros(Int64, number_of_files)
    
    speedups = zeros(number_of_files, number_of_run_types)
    speedup_iteration_average_runtimes = zeros(number_of_files, number_of_run_types, 2) ## the averate iteration runtimes that went in to the speedup calculation


    run_keys_without_rhf = run_keys[1:end .!= findfirst(x->x == rhf_run_key, run_keys)]


    file_index = 1
    file_results = []
    for path in run_file_paths
        results =  deserialize(path)        
        push!(file_results,results)
        run_times = zeros(number_of_run_types, number_of_samples)

        basis_count, aux_basis_count = get_number_of_basis_functions(results, rhf_run_key, df_run_key)
        number_of_basis_functions[file_index] = basis_count
        number_of_aux_basis_functions[file_index] = aux_basis_count
                
        avg_iteration_one_times[file_index, :] = calculate_average_iteration(results, run_keys, 1)
        avg_iteration_two_times[file_index, :] = calculate_average_iteration(results, run_keys, 2)
        scf_iteration_count[file_index, :,:] = calculate_scf_iteration_count(results, run_keys, number_of_samples)
        df_iteration_count[file_index, :,:] = calculate_df_scf_iteration_count(results, run_keys, number_of_samples)
        
        run_index = 1
        for run_key in run_keys
            run_times[run_index, :] .= get_runtimes(results, run_key)
            avg_run_times[file_index,run_index] = calculate_average_runtime(results, run_key)            
            energies[file_index,run_index] = get_result_run_energy(results, run_key)
            avg_iteration_time[file_index, run_index] = calculate_average_runtime_for_comparison(results, run_key, 10000) #avg iteration time for all iterations
            run_index += 1
        end
        speedup_comarison_index = 1
        for run_key in run_keys_without_rhf
            speedup, rhf_avg_iteration_runtime, comparison_avg_iteration_runtime = calculate_speedup(results, rhf_run_key, run_key)
            speedup_iteration_average_runtimes[file_index, speedup_comarison_index, 1] = rhf_avg_iteration_runtime
            speedup_iteration_average_runtimes[file_index, speedup_comarison_index, 2] = comparison_avg_iteration_runtime
            speedups[file_index, speedup_comarison_index] = speedup
            speedup_comarison_index += 1
        end
        file_prefix = "$(result_file_prefix)_$(file_index)" 
        create_run_time_csv(run_times, run_keys, run_names, file_prefix)
        file_index += 1
    end


    create_Δ_E_csv(rhf_run_key, rhf_run_name, energies, run_keys, run_names, result_file_prefix)
    create_iteration_count_csv(scf_iteration_count, run_names, "$(result_file_prefix)")
    create_iteration_count_csv(df_iteration_count, run_names, "$(result_file_prefix)_df")
    create_avg_runtime_csv(avg_run_times, run_names, result_file_prefix)
    create_avg_iteration_csv(avg_iteration_time, run_names, result_file_prefix)
    create_iteration_time_csv(avg_iteration_one_times, run_names, result_file_prefix,1)
    create_iteration_time_csv(avg_iteration_two_times, run_names, result_file_prefix,2)
    create_basis_count_csv(number_of_basis_functions, number_of_aux_basis_functions, result_file_prefix)


    run_keys_without_rhf_and_GUESS = run_keys_without_rhf[1:end .!= findfirst(x->contains(x, "RHF_DF_GUESS"), run_keys_without_rhf)]
    speedups_without_Guess = speedups[:,1:end .!= findfirst(x->contains(x, "RHF_DF_GUESS"), run_keys_without_rhf)]

    run_keys_without_without_GPU_AND_GUESS = run_keys_without_rhf_and_GUESS[1:end .!= findfirst(x->contains(x, "GPU"), run_keys_without_rhf_and_GUESS)]
    speedups_without_GPU_AND_GUESS = speedups_without_Guess[:,1:end .!= findfirst(x->contains(x, "GPU"), run_keys_without_rhf_and_GUESS)]

    run_keys_without_TENOP_AND_GUESS = run_keys_without_rhf_and_GUESS[1:end .!= findfirst(x->contains(x, "TENOP"), run_keys_without_rhf_and_GUESS)]
    speedups_without_TENOP_AND_GUESS = speedups_without_Guess[:,1:end .!= findfirst(x->contains(x, "TENOP"), run_keys_without_rhf_and_GUESS)]

    plot_df_scf_speedups(speedups, run_keys_without_rhf, result_file_prefix, 
    "RHF vs DF-RHF Speedup: $(n_threads) threads, $(n_gpu) GPUs", 
    test_set_name)
    plot_df_scf_speedups(speedups_without_GPU_AND_GUESS, run_keys_without_without_GPU_AND_GUESS, "$(result_file_prefix)_withoutGPUandGUESS",
     "RHF vs. DF-RHF Speedup CPU Algorithms: $(n_threads) threads",
     test_set_name)
    plot_df_scf_speedups(speedups_without_TENOP_AND_GUESS, run_keys_without_TENOP_AND_GUESS,  "$(result_file_prefix)_GPU", 
    "RHF vs DF-RHF Speedup GPU Algorithm: $(n_threads) threads, $(n_gpu) GPU",
     test_set_name)

    plot_time_vs_basis_function(number_of_basis_functions, avg_iteration_time, run_names, "$(result_file_prefix)_avg_iteration_time", "$(test_set_name) Average Iteration Times: $(n_threads) threads")
 
end 


function process_s22_3(path_to_results, result_file_prefix, number_of_samples, threads)
    
    DF_RHF_BLAS = "DF_RHF_BLAS"
    RHF_HCORE = "RHF_HCORE"
    RHF_run_name = "RHF"    

    run_keys = [RHF_HCORE, DF_RHF_BLAS]
    run_names = [RHF_run_name, "DF BLAS"]

    run_file_names = []
    validate_results(path_to_results)

    output_files = readdir(path_to_results)
    output_file_paths = path_to_results .* output_files
    for data_path in output_file_paths
        if !contains(data_path, ".data")
            continue
        end
        push!(run_file_names, data_path)
    end

    process_and_plot_results(run_keys, run_names, run_file_names, RHF_HCORE, RHF_run_name, DF_RHF_BLAS, result_file_prefix, number_of_samples
    ,"S22_3 Density Fitting Speedups vs RHF:", "S22_3", threads, 0)

end