#include <cuda_runtime.h>
#include <cstdio>
#include <iostream>
#include <cstdlib>
#include "stencil.cuh"

int main(int argc, char* argv[]) {
    size_t n = std::stoull(argv[1]);
    unsigned int R = std::stoull(argv[2]);
    unsigned int threads_per_block = std::stoul(argv[3]);
    unsigned int mask_len = 2 * R + 1;

    float* h_image = new float[n];
    float* h_mask = new float[mask_len];

    for (unsigned int i = 0; i < n; ++i) {
        h_image[i] = 2.0f * (static_cast<float>(rand()) / RAND_MAX) - 1.0f;
    }
    for (unsigned int i = 0; i < mask_len; ++i) {
        h_mask[i] = 2.0f * (static_cast<float>(rand()) / RAND_MAX) - 1.0f;
    }

    float* d_image;
    float* d_mask;
    float* d_output;
    cudaMalloc(&d_image, n * sizeof(float));
    cudaMalloc(&d_mask, mask_len * sizeof(float));
    cudaMalloc(&d_output, n * sizeof(float));

    cudaMemcpy(d_image, h_image, n * sizeof(float), cudaMemcpyHostToDevice);
    cudaMemcpy(d_mask, h_mask, mask_len * sizeof(float), cudaMemcpyHostToDevice);

    cudaEvent_t start, stop;
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    cudaEventRecord(start);
    stencil(d_image, d_mask, d_output, n, R, threads_per_block);
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);

    float milliseconds = 0.0f;
    cudaEventElapsedTime(&milliseconds, start, stop);

    float last; 
    cudaMemcpy(&last, d_output + n - 1, sizeof(float), cudaMemcpyDeviceToHost);

    std::cout << last << std::endl;
    std::cout << milliseconds << std::endl;

    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(d_image);
    cudaFree(d_mask);
    cudaFree(d_output);
    delete[] h_image;
    delete[] h_mask;

    return 0;
}
// nvcc task2.cu stencil.cu -Xcompiler -O3 -Xcompiler -Wall -Xptxas -O3 -std c++17 -o task2