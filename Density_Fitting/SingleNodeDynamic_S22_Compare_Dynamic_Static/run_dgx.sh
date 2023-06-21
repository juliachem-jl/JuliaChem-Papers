export JULIA_NUM_THREADS=38
export OMP_NUM_THREADS=38
export proj_dir=/home/jackson/source/JuliaChem.jl
julia --proj=$proj_dir --check-bounds=no --math-mode=fast --optimize=3 --inline=yes --compiled-modules=yes ./density-fitting-vs-rhf.jl > ./results/run.log
