#include <iostream>
#include <cstdlib>
#include <cuda_runtime.h>
#include "matmul.cuh"

int main(int argc, char* argv[]) {
    size_t n = std::stoull(argv[1]);
    unsigned int threads_per_block = std::stoul(argv[2]);
    size_t bytes = n * n * sizeof(float);

    float* A = new float[n * n];
    float* B = new float[n * n];

    for (size_t i = 0; i < n * n; i++) {
        A[i] = 2.0f * rand() / RAND_MAX - 1.0f;
        B[i] = 2.0f * rand() / RAND_MAX - 1.0f;
    }

    float *d_A, *d_B, *d_C;
    cudaMalloc(&d_A, bytes);
    cudaMalloc(&d_B, bytes);
    cudaMalloc(&d_C, bytes);

    cudaMemcpy(d_A, A, bytes, cudaMemcpyHostToDevice);
    cudaMemcpy(d_B, B, bytes, cudaMemcpyHostToDevice);

    cudaEvent_t start, stop;
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    cudaEventRecord(start);
    matmul(d_A, d_B, d_C, n, threads_per_block);
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);

    float milliseconds;
    cudaEventElapsedTime(&milliseconds, start, stop);

    float last;
    cudaMemcpy(&last, d_C + n * n - 1, sizeof(float), cudaMemcpyDeviceToHost);

    std::cout << last << std::endl;
    std::cout << milliseconds << std::endl;

    cudaFree(d_A);
    cudaFree(d_B);
    cudaFree(d_C);
    delete[] A;
    delete[] B;
    cudaEventDestroy(start);
    cudaEventDestroy(stop);

    return 0;
}
// nvcc task1.cu matmul.cu -Xcompiler -O3 -Xcompiler -Wall -Xptxas -O3 -std c++17 -o task1