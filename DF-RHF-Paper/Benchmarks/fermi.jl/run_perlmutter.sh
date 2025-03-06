
#run on a single interactive node of Perlmutter GPU (1-64 core AMD CPU)
export project_path='/pscratch/sd/j/jhayes1/source/JuliaChem.jl/fermi_jl'
module load julia

export CRAY_ACCEL_TARGET=nvidia80
export MPICH_GPU_SUPPORT_ENABLED=0

srun -N 1 -n 1 --cpu-bind=socket --cpu-bind=v  julia --threads=64 --project=$project_path '/pscratch/sd/j/jhayes1/source/JuliaChem.jl/JuliaChem-Papers/DF-RHF-Paper/Benchmarks/fermi.jl/run_s22_3.jl' &> ./s22_3_srun.out