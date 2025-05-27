using PackageCompiler
try
    println("Threads.nthreads = ",Threads.nthreads())
catch 
    println("Threads not available")
end
PackageCompiler.create_sysimage(; sysimage_path="/pscratch/sd/j/jhayes1/source/JuliaChem.jl/JuliaChem_sysimg_GPU.so",
                                                     precompile_execution_file="/pscratch/sd/j/jhayes1/source/JuliaChem.jl/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/0.4.4/S22_3_compile/perlmutter/run.jl")
println("done creating sysimage");flush(stdout)

