export JULIA_NUM_THREADS=40
export OMP_NUM_THREADS=40

#use sysimg
# julia -J"../SYSIMG/JuliaChem.so" --check-bounds=no --math-mode=fast --optimize=3 --inline=yes --compiled-modules=yes ./density-fitting-vs-rhf.jl

# use without sysimg
julia --check-bounds=no --math-mode=fast --optimize=3 --inline=yes --compiled-modules=yes ./density-fitting-vs-rhf.jl > ./results/density_fitting_dynamic_1rank_40_thread_dgx_benchmark_reruns15.log
