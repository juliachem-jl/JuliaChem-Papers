# using BLASBLAS
using LinearAlgebra

function do_benchmark(p,i, blas_threads, use_p_as_min_threads=false)
    if use_p_as_min_threads
        BLAS.set_num_threads(min(p, Threads.nthreads()))
        blas_threads = BLAS.get_num_threads()
    else        
        BLAS.set_num_threads(blas_threads)
    end
    coeff = rand(Float64, p, i)
    density = zeros(Float64, p, p)
    gemm_times = []
    for ii in 1:10
        @elapsed gemm_time = @elapsed BLAS.gemm!('N','T', 1.0, coeff, coeff, 0.0, density)
        push!(gemm_times, gemm_time)
    end
    println("p = ", p, ", i = ", i, ", blas_threads = ", blas_threads, ", average time = ", sum(gemm_times[2:end])/(length(gemm_times)-1))


end

function main()
    blas_threads = 1
    run_benchmark_set(blas_threads)
    println(" ")
    blas_threads = 2
    run_benchmark_set(blas_threads)
    println(" ")

    blas_threads=64
    run_benchmark_set(blas_threads)
    println(" ")


end
function run_benchmark_set(blas_threads)
    do_benchmark(20, 4, blas_threads)
    do_benchmark(40, 8, blas_threads)
    do_benchmark(60, 12, blas_threads)
    do_benchmark(80, 16, blas_threads)   
    do_benchmark(100, 20, blas_threads)
    do_benchmark(120, 24, blas_threads)
    do_benchmark(140, 28, blas_threads)
    do_benchmark(160, 32, blas_threads)
    do_benchmark(180, 36, blas_threads)
    do_benchmark(200, 40,  blas_threads)
    do_benchmark(400, 80,  blas_threads)
    do_benchmark(600, 120, blas_threads)
    do_benchmark(800, 160, blas_threads)
    do_benchmark(1000, 200, blas_threads)
    do_benchmark(1200, 240, blas_threads)
    do_benchmark(1400, 280, blas_threads)
    do_benchmark(1600, 320, blas_threads)
    do_benchmark(1800, 360, blas_threads)
end

println("open blas")
main()
using BLISBLAS
println("blis")
main()
