using Fermi
include("../Scripts/input_output_file_helper.jl") 

# based off of test_RHF.jl in github.com/FermiQC/Fermi.jl/test
function run_test(path::String, basis::String, aux_basis::String)
    # Load the molecule
    mol = open(f->read(f,String), path)
    Fermi.Options.set("molstring", mol)

    Fermi.Options.set("rhf_alg", 1)
    Fermi.Options.set("df", true)
    Fermi.Options.set("basis", basis)
    Fermi.Options.set("jkfit", aux_basis)

    # Run the calculation
    wf = @energy rhf 

end

function main(start_index::Int = 1, end_index::Int = 1)
    path_of_script =  @__DIR__
    path_to_inputs = joinpath(path_of_script, "../../Inputs/S22_3_xyz")
    paths, names = get_file_pathsV1(path_to_inputs, ".xyz")
    # full_paths = [joinpath(path_to_inputs, path) for path in paths]

    println("inputs to run are: ", paths[start_index:end_index]);flush(stdout)

    for path in paths[start_index:end_index]
        println("running test for ", path);flush(stdout)
        run_test(path, "cc-pvdz", "cc-pvdz-jkfit")
    end
end

main(1, 3)
println("start test after precompile")

main(1,25)