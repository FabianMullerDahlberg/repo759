#include "reduce.cuh"
#include <cuda_runtime.h>
#include <iostream>
#include <cstdlib>

int main(int argc, char **argv)
{
    if (argc != 3) return 1;

    unsigned int N = std::atoi(argv[1]);
    unsigned int threads = std::atoi(argv[2]);
    unsigned int blocks = (N + 2 * threads - 1) / (2 * threads);

    // Allocate and initialize host array
    float *h_input = new float[N];

    for (unsigned int i = 0; i < N; ++i)
        h_input[i] = 2.0f * (static_cast<float>(rand()) / RAND_MAX) - 1.0f;

    // Allocate device arrays
    float *d_input, *d_output;
    cudaMalloc(&d_input, N * sizeof(float));
    cudaMalloc(&d_output, blocks * sizeof(float));

    // Copy input to device
    cudaMemcpy(d_input, h_input, N * sizeof(float), cudaMemcpyHostToDevice);

    // Create timing events
    cudaEvent_t start, stop;
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    // Perform and time reduction
    cudaEventRecord(start);
    reduce(&d_input, &d_output, N, threads);
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);

    float ms;
    cudaEventElapsedTime(&ms, start, stop);

    // Copy final sum back to host
    float result;
    cudaMemcpy(&result, d_input, sizeof(float), cudaMemcpyDeviceToHost);

    // Print results
    std::cout << result << std::endl;
    std::cout << ms << std::endl;

    // Free allocated memory and events
    cudaFree(d_input);
    cudaFree(d_output);
    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    delete[] h_input;

    return 0;
}
// nvcc task2.cu reduce.cu -Xcompiler -O3 -Xcompiler -Wall -Xptxas -O3 -std c++17 -o task2