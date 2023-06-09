using Random
struct Frame
    fragments
    atom_count
end

struct Fragment
    atoms
end


mutable struct Atom
    chemical_symbol::String
    x_coordinate::Float64
    y_coordinate::Float64
    z_coordinate::Float64
end

function write_frames_to_xyz(frames, output_file_path)
    io = open(output_file_path, "w+")
    frame_index = 1
    for frame in frames
        write(io, "$(frame.atom_count)\n")
        write(io, "Frame $(frame_index)\n")
        for fragment in frame.fragments
            for atom in fragment.atoms
                write(io, "$(atom.chemical_symbol) $(atom.x_coordinate) $(atom.y_coordinate) $(atom.z_coordinate)\n")
            end
        end
        frame_index += 1
    end
end



```
    Creates latice of water in a cubic latice with a given number of water molecules 2 angstroms apart
```
function generate_water_cluster(side_length)
    origin_O = Atom("O", 0, 0, 0)
    origin_H1 = Atom("H", 0.86681, 0.67723, 0)
    origin_H2 = Atom("H", -0.86681, 0.67723, 0)
    water_count = 0

    lattice_distance =2.0

    index = 0
    fragments = []
    for cartesian_index in CartesianIndices((side_length, side_length, side_length))
        x = (cartesian_index[1] - 1 )*rand()
        y = (cartesian_index[2] - 1)
        z = (cartesian_index[3] - 1)

        O = Atom("O",  lattice_distance*x , lattice_distance*y, lattice_distance*z)
        H1 = Atom("H", lattice_distance*x + origin_H1.x_coordinate, lattice_distance*y + origin_H1.y_coordinate, lattice_distance*z + origin_H1.z_coordinate)
        H2 = Atom("H", lattice_distance*x + origin_H2.x_coordinate, lattice_distance*y + origin_H2.y_coordinate, lattice_distance*z + origin_H2.z_coordinate)

        push!(fragments, Fragment([O, H1, H2]))

        water_count += 1
    end
    frame = Frame(fragments, water_count*3)

    return frame, water_count
end

function main(side_length)
    frame, water_count = generate_water_cluster(side_length)
    println("Water count: $(water_count)")
    working_dir = pwd()
    mkdir("$(working_dir)/$(water_count)")
    water_lattice_path = "$(working_dir)/$(water_count)/water_lattice_$(water_count)"
    water_cluster_path = "$(working_dir)/$(water_count)/water_cluster_$(water_count)"
    script_path = "$(water_lattice_path)_obminimize_script.sh"
    write_frames_to_xyz([frame], "$(water_lattice_path).xyz")
    io = open(script_path, "w")
    write(io, "obminimize -o xyz $(water_lattice_path).xyz > $(water_cluster_path).xyz")
    close(io)
    run(`chmod +x $(script_path)`)
end

function calculate_volume_and_radius_for_number_of_waters(water_count)
    mol = 6.02214076e23
    density = 1.0
    angs_3_per_ml = 1e-24
    g_water_per_mol = 18.01528
    
    volume = water_count/(angs_3_per_ml*mol*density)  *g_water_per_mol
    radius = (3*volume/(4*pi))^(1/3)  
    return volume, radius

end

println(10)
println(calculate_volume_and_radius_for_number_of_waters(10.0))

for i in 1:20
    println(i*10.0)
    println(calculate_volume_and_radius_for_number_of_waters(i*100.0))
end