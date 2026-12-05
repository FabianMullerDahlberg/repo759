#include "reduce.cuh"
#include <cuda_runtime.h>
#include <utility>

__global__ void reduce_kernel(float *g_idata, float *g_odata, unsigned int n)
{
    extern __shared__ float sdata[];

    unsigned int tid = threadIdx.x;
    unsigned int i = blockIdx.x * (blockDim.x * 2) + tid;

    // First add during global memory load
    sdata[tid] = (i < n) ? g_idata[i] : 0.0f;
    if (i + blockDim.x < n)
        sdata[tid] += g_idata[i + blockDim.x];

    __syncthreads();

    // Reduction in shared memory
    for (unsigned int s = blockDim.x / 2; s > 0; s >>= 1) {
        if (tid < s)
            sdata[tid] += sdata[tid + s];
        __syncthreads();
    }

    // Write the partial sum for this block
    if (tid == 0)
        g_odata[blockIdx.x] = sdata[0];
}

__host__ void reduce(float **input, float **output, unsigned int N,
                     unsigned int threads_per_block)
{
    unsigned int n = N;
    unsigned int blocks;
    size_t shared_bytes = threads_per_block * sizeof(float);

    while (n > 1) {
        blocks = (n + 2 * threads_per_block - 1) / (2 * threads_per_block);

        reduce_kernel<<<blocks, threads_per_block, shared_bytes>>>(*input, *output, n);

        std::swap(*input, *output);
        n = blocks;
    }

    cudaDeviceSynchronize();
}