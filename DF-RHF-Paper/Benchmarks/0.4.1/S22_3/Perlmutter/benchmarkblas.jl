using LinearAlgebra
using MKL 



function main()
    n = 1000

    A = rand(n,n)
    B = rand(n,n)
    C = zeros(n,n)

    println("Starting benchmark..."); flush(stdout);
    BLAS.set_num_threads(64)

    times = zeros(5)
    for i = 1:5
        times[i] =  @elapsed BLAS.gemm!('N', 'N', 1.0, A, B, 0.0, C)
        println("Time: ", times[i]); flush(stdout);
    end

    println("Average time: ", sum(times)/length(times)); flush(stdout);

    BLAS.set_num_threads(128)

    times = zeros(5)
    for i = 1:5
        times[i] =  @elapsed BLAS.gemm!('N', 'N', 1.0, A, B, 0.0, C)
        println("Time: ", times[i]); flush(stdout);

    end

    println("Average time: ", sum(times)/length(times)); flush(stdout);


end

main()