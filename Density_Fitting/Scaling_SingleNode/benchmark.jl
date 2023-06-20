#=============================#
#== put needed modules here ==#
#=============================#
using JuliaChem
using MPI
using Base.Threads

function run_julia_chem(molecule, driver, model, keywords)
  println("=======================================")
  comm = MPI.COMM_WORLD
  if MPI.Comm_rank(comm) == 0
    println(" ")
    println("Number of worker processes: ", MPI.Comm_size(comm))
    println("Number of threads per process: ", Threads.nthreads())
    println("Number of threads in total: ",
    MPI.Comm_size(comm)*Threads.nthreads())
  end
  println("=======================================")

  #== generate basis set ==#
  mol, basis = JuliaChem.JCBasis.run(molecule, model; output=2)          

  #== compute molecular inform ation ==#
  JuliaChem.JCMolecule.run(mol)


  #== perform scf calculation ==#
  @time begin
    start_time = time()
    rhf_energy = JuliaChem.JCRHF.Energy.run(mol, basis, keywords["scf"]; 
      output=2) 
    end_time = time()
    rhf_energy["Timings"].run_time = end_time - start_time
  end

  println("scf time: $(rhf_energy["Timings"].run_time)")
  keywords["prop"] = Dict()
  keywords["prop"]["mo energies"] = true
  keywords["prop"]["mulliken"] = true
  keywords["prop"]["multipole"] = "dipole"

  #== compute molecular properties ==# 
  rhf_properties = JuliaChem.JCRHF.Properties.run(mol, basis, rhf_energy, keywords["prop"],
    output=2)  
  
  return rhf_energy, rhf_properties, basis 
end


#================================#
#== JuliaChem execution script ==#
#================================#
function run_df_rhf(input_file, basis = "", auxilliary_basis = "", df_is_guess = false, guess = "", contraction_mode = "", load = "")
  try
    #== read in input file ==#
    molecule, driver, model, keywords = JuliaChem.JCInput.run(input_file;       
      output=2)       
    
    if length(basis) > 0
       model["basis"] = basis
    end
    
    if length(auxilliary_basis) > 0
      model["auxiliary_basis"] = auxilliary_basis
    end

    if length(load) > 0 
        keywords["scf"]["load"] = load #todo use constant
    end
    
    if df_is_guess
      keywords["scf"]["scf_type"] = "rhf" #todo use constant    
      keywords["scf"]["guess"] = "df" #todo use constant    
      keywords["scf"]["df_dele"] = 1E-3 #todo use constant
      keywords["scf"]["df_drms"] = 1E-3 #todo use constant
    else
      keywords["scf"]["scf_type"] = "df" #todo use constant
      keywords["scf"]["dele"] = 1E-6
      keywords["scf"]["rmsd"] = 1E-6
      keywords["scf"]["df_dele"] = 1E-6
      keywords["scf"]["df_rmsd"] = 1E-6
      if length(guess) > 0
        keywords["scf"]["guess"] = guess #todo use constant
      end
    end

    if length(contraction_mode) > 0
      println("using non default contraction mode $(contraction_mode)")
      keywords["scf"]["contraction_mode"] = contraction_mode #todo use constant
    end

    rhf_energy, rhf_properties, basis = run_julia_chem(molecule, driver, model, keywords)

    return (Energy = rhf_energy, Properties = rhf_properties, Keywords = keywords, Model = model, Molecule = molecule, Basis = basis) 
  catch e                                                                       
    bt = catch_backtrace()                                                      
    msg = sprint(showerror, e, bt)                                              
    println(msg)                                                                
                                                                                
    JuliaChem.finalize()                                                        
    exit()                                                                      
  end   
end

#================================#
#== JuliaChem execution script ==#
#================================#
function run_rhf(input_file, basis = "", guess = "", load="")
  try
    #== read in input file ==#
    molecule, driver, model, keywords = JuliaChem.JCInput.run(input_file;       
      output=2)   
      
    if length(basis) > 0
        model["basis"] = basis
    end 
    if length(guess) > 0
      keywords["scf"]["guess"] = guess #todo use constant
    end
    if length(load) > 0 
        keywords["scf"]["load"] = load #todo use constant
    end
    
    keywords["scf"]["dele"] = 1E-6
    keywords["scf"]["rmsd"] = 1E-6
    keywords["scf"]["scf_type"] = "rhf"
    keywords["scf"]["contraction_mode"] = "none"

    rhf_energy, rhf_properties, basis = run_julia_chem(molecule, driver, model, keywords)

    return (Energy = rhf_energy, Properties = rhf_properties, Keywords = keywords, Model = model, Molecule = molecule, Basis = basis) 
  catch e                                                                       
    bt = catch_backtrace()                                                      
    msg = sprint(showerror, e, bt)                                              
    println(msg)                                                                
                                                                                
    JuliaChem.finalize()                                                        
    exit()                                                                      
  end   
end


function do_named_run_rhf(test_results, iter, name, input_file_path, basis,  guess, load)
  println("Running $name test: $iter")
  results = run_rhf(input_file_path, basis, guess, load)
  collect_run_results(test_results, name, results, iter)
  flush(stdout)
end

function do_named_run_dfrhf(test_results, iter, name, input_file_path, basis, aux_basis ,guess, df_is_guess, contraction_mode, load)
  println("Running $name test: $iter")
  results = run_df_rhf(input_file_path, basis, aux_basis, df_is_guess, guess, contraction_mode, load)
  collect_run_results(test_results, name, results, iter)
  flush(stdout)
end

function collect_run_results(results, run_name, rhf_results, iter)
  results_dict = Dict()
  results_dict["Keywords"] = rhf_results.Keywords
  results_dict["Molecule"] = rhf_results.Molecule
  results_dict["Model"] = rhf_results.Model
  results_dict["Energy"] = rhf_results.Energy["Energy"]
  results_dict["Iteration_Times"] = rhf_results.Energy["Timings"].iteration_times
  results_dict["Run_Time"] = rhf_results.Energy["Timings"].run_time
  results_dict["density_fitting_iteration_range_start"] = rhf_results.Energy["Timings"].density_fitting_iteration_range[1]
  results_dict["density_fitting_iteration_range_end"] = rhf_results.Energy["Timings"].density_fitting_iteration_range[end]
  results_dict["Properties"] = rhf_results.Properties

  if typeof(rhf_results.Basis) == JuliaChem.JCBasis.CalculationBasisSets
      results_dict["Basis_Count"] =  rhf_results.Basis.primary.norb
      results_dict["Aux_Basis_Count"] = rhf_results.Basis.auxillary.norb
  else
      results_dict["Basis_Count"] = rhf_results.Basis.norb
  end
  results[run_name][iter] = results_dict
end
