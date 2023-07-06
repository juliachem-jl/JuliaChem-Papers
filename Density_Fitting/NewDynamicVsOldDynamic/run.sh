#!/bin/bash


export JULIA_NUM_THREADS=10
export OMP_NUM_THREADS=10

/usr/local/bin/mpiexec -np 2 julia --project=/home/jackson/source/JuliaChem.jl --check-bounds=no --math-mode=fast --optimize=3 --inline=yes --compiled-modules=yes ./run-test.jl > ./results/twoproc_dynamic_new.log

# export JULIA_NUM_THREADS=10
# export OMP_NUM_THREADS=10
# rerun after chaning 
##  else #== worker ranks perform actual computations on quartets ==#
        # do_dynamic_worker(task, thread_number, batch_size, F_thread, D,
# to 
# elseif rank > 0 #== worker ranks perform actual computations on quartets ==#
        # do_dynamic_worker(task, thread_number, batch_size, F_thread, D,

# /usr/local/bin/mpiexec -np 2 julia --project=/home/jackson/source/JuliaChem.jl --check-bounds=no --math-mode=fast --optimize=3 --inline=yes --compiled-modules=yes ./run-test.jl > ./results/twoproc_dynamic_old.log
