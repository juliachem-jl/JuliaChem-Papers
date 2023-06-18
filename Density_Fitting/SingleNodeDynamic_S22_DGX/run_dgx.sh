export JULIA_NUM_THREADS=38

#use sysimg
# julia -J"../SYSIMG/JuliaChem.so" --check-bounds=no --math-mode=fast --optimize=3 --inline=yes --compiled-modules=yes ./density-fitting-vs-rhf.jl

# use without sysimg
julia --proj=/home/jackson/source/JuliaChem.jl --check-bounds=no --math-mode=fast --optimize=3 --inline=yes --compiled-modules=yes ./density-fitting-vs-rhf.jl > ./results_run2/s22_dgx_38_threads.log
