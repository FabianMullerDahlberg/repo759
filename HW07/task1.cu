#include "matmul.cuh"
#include <cuda_runtime.h>
#include <iostream>
#include <cstdlib>

template <typename T>
void test(unsigned int n, unsigned int block_dim,
          void (*matmul)(const T*, const T*, T*, unsigned int, unsigned int))
{
    size_t N = static_cast<size_t>(n) * n;
    size_t bytes = N * sizeof(T);

    T *A, *B, *C;
    cudaMallocManaged(&A, bytes);
    cudaMallocManaged(&B, bytes);
    cudaMallocManaged(&C, bytes);

    // Initialize matrices
    for (size_t i = 0; i < N; ++i) {
        A[i] = static_cast<T>(rand() % 10);
        B[i] = static_cast<T>(rand() % 10);
        C[i] = 0;
    }

    // Move managed memory to GPU before timing
    int device;
    cudaGetDevice(&device);

    cudaMemLocation location;
    location.type = cudaMemLocationTypeDevice;
    location.id = device;

    cudaMemPrefetchAsync(A, bytes, location, 0, 0);
    cudaMemPrefetchAsync(B, bytes, location, 0, 0);
    cudaMemPrefetchAsync(C, bytes, location, 0, 0);
    cudaDeviceSynchronize();

    // Create timing events
    cudaEvent_t start, stop;
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    // Execute and time matrix multiplication
    cudaEventRecord(start);
    matmul(A, B, C, n, block_dim);
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);

    float ms;
    cudaEventElapsedTime(&ms, start, stop);

    // Print results
    std::cout << C[0] << std::endl;
    std::cout << C[N - 1] << std::endl;
    std::cout << ms << std::endl;

    // Clean up
    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(A);
    cudaFree(B);
    cudaFree(C);
}

int main(int argc, char** argv)
{
    if (argc != 3) return 1;

    unsigned int n = std::atoi(argv[1]);
    unsigned int block_dim = std::atoi(argv[2]);

    test<int>(n, block_dim, matmul_1);
    test<float>(n, block_dim, matmul_2);
    test<double>(n, block_dim, matmul_3);

    return 0;
}
// nvcc task1.cu matmul.cu -Xcompiler -O3 -Xcompiler -Wall -Xptxas -O3 -std c++17 -o task1
// ./task1 1024 16