using Base.Threads
using BLASBenchmarksCPU
threads = Threads.nthreads()
println("threads = $threads")
println("running benchmark ")
rb = runbench(sizes = logspace(100, 1000, 5), libs=[:Octavian, :OpenBLAS, :MKL, :BLIS])
display(rb)
pathhh = "/pscratch/sd/j/jhayes1/source/JuliaChem.jl/JuliaChem-Papers/DF-RHF-Paper/HardwareBenchmarks"
plot(rb, plot_filename="srun_cpu_node_gbenchmark_$threads", plot_directory=pathhh ,displayplot = false);

# using LinearAlgebra
# using BLISBLAS

# using Base.Threads
# function run_gemv_single_thread(B,V,J)
#     pq = size(B,2)

#     pq_per_thread = div(pq, Threads.nthreads())

#     Threads.@threads for thread in 1:Threads.nthreads()
#         range = (thread-1)*pq_per_thread+1:thread*pq_per_thread
#         if thread == Threads.nthreads()
#             range = (thread-1)*pq_per_thread+1:pq
#         end
#         BLAS.gemv!('T', 2.0, view(B,:,range), V, 0.0, view(J,range))
#     end
# # end

# function run_gemv(B,V,J)
#     BLAS.gemv!('N', 2.0, B, V, 0.0, J)
# end

# function main_gemv()
#     println("gemv")

#     BLAS.set_num_threads(1)
#     Q = 11550
#     pq = 555784

#     B = rand(Float64, pq, Q)
#     V = rand(Float64, Q)
#     J_threaded = zeros(Float64, pq)
#     # time = @elapsed run_gemv_single_thread(B,V,J_threaded);println("time = ", time)
#     # time = @elapsed run_gemv_single_thread(B,V,J_threaded);println("time = ", time)
#     # time = @elapsed run_gemv_single_thread(B,V,J_threaded);println("time = ", time)

#     # FLOPs = 2*Q*pq
#     # GFLOPs = FLOPs/time/10^9
#     # TFLOPs = FLOPs/time/10^12


#     # println("GFLOPs: ", GFLOPs)
#     # println("TFLOPs: ", TFLOPs)

#     println("multi thread single thread blas")
#     println("threads = ", Threads.nthreads())
#     BLAS.set_num_threads(Threads.nthreads())
#     println("BLAS threads = ", BLAS.get_num_threads())



#     J = zeros(Float64, pq)

#     time = @elapsed run_gemv(B,V,J);println("time = ", time)
#     time = @elapsed run_gemv(B,V,J);println("time = ", time)
#     time = @elapsed run_gemv(B,V,J);println("time = ", time)
       
#     FLOPs = 2*Q*pq
#     GFLOPs = FLOPs/time/10^9
#     TFLOPs = FLOPs/time/10^12
#     println("multi_threaded blas")
#     println("threads = ", Threads.nthreads())
#     BLAS.set_num_threads(Threads.nthreads())
#     println("GFLOPs: ", GFLOPs)
#     println("TFLOPs: ", TFLOPs)

#     # #check that the results are the same
#     # println("check that the results are the same")
#     # diff = abs.(J-J_threaded)
#     # println("max diff = ", maximum(diff))

# end

# function run(W,K, p, Q, occ)
#         BLAS.gemm!('T', 'N', 1.0, W,W, 0.0, K)
# end

# function main_gemm(p,Q,occ)
#     println("gemm")
#     BLAS.set_num_threads(Threads.nthreads())
#     println("BLAS threads = ", BLAS.get_num_threads())
#     println("p = ", p)
#     println("Q = ", Q)
#     println("occ = ", occ)
    

#     W = rand(Float64, (Q*occ,p))
#     K = zeros(Float64, (p,p))

#     time = @elapsed run(W, K, p, Q, occ);println("time = ", time)
#     time = @elapsed run(W, K, p, Q, occ);println("time = ", time)
#     # time = @elapsed run(W, K, p, Q, occ);println("time = ", time)

#     FLOPs = 2*Q*occ*p^2
#     GFLOPs = FLOPs/time/10^9
#     TFLOPs = FLOPs/time/10^12
#     println("GFLOPs: ", GFLOPs)
#     println("TFLOPs: ", TFLOPs)


    
# end

# # main_gemv()




# occ = 81
# p   = 510
# Q   = 1950 
# main_gemm(p,Q,occ)
# occ = 161
# p   = 1010
# Q   = 3870 
# main_gemm(p,Q,occ)
# occ = 241
# p   = 1510
# Q   = 5790 
# main_gemm(p,Q,occ)
# occ = 321
# p   = 2010
# Q   = 7710 
# main_gemm(p,Q,occ)
# occ = 401
# p   = 2510
# Q   = 9630 



