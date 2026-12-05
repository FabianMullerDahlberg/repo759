
#include "matmul.cuh"
#include <cuda_runtime.h>

template <typename T>
__global__ void matmul_kernel(const T *A, const T *B, T *C, unsigned int n)
{
    unsigned int tx = threadIdx.x, ty = threadIdx.y;
    unsigned int block_dim = blockDim.x;
    unsigned int row = blockIdx.y * block_dim + ty;
    unsigned int col = blockIdx.x * block_dim + tx;

    // Two dynamically allocated shared-memory tiles
    extern __shared__ unsigned char shared[];
    T *As = reinterpret_cast<T*>(shared);
    T *Bs = As + block_dim * block_dim;

    T Csub = 0;

    // Move across A horizontally and B vertically
    for (unsigned int tile = 0; tile < (n + block_dim - 1) / block_dim; ++tile) {
        unsigned int aCol = tile * block_dim + tx;
        unsigned int bRow = tile * block_dim + ty;

        // Load tiles, padding out-of-bounds entries with zero
        As[ty * block_dim + tx] = (row < n && aCol < n) ? A[row * n + aCol] : T(0);
        Bs[ty * block_dim + tx] = (bRow < n && col < n) ? B[bRow * n + col] : T(0);

        __syncthreads();

        // Compute partial dot product using shared memory
        for (unsigned int k = 0; k < block_dim; ++k)
            Csub += As[ty * block_dim + k] * Bs[k * block_dim + tx];

        __syncthreads();
    }

    // Write result to global memory
    if (row < n && col < n)
        C[row * n + col] = Csub;
}

template <typename T>
__host__ void matmul(const T *A, const T *B, T *C, unsigned int n, unsigned int block_dim)
{
    dim3 threads(block_dim, block_dim);
    dim3 blocks((n + block_dim - 1) / block_dim, (n + block_dim - 1) / block_dim);

    size_t shared_bytes = 2 * block_dim * block_dim * sizeof(T);

    matmul_kernel<T><<<blocks, threads, shared_bytes>>>(A, B, C, n);
    cudaDeviceSynchronize();
}

__host__ void matmul_1(const int *A, const int *B, int *C, unsigned int n, unsigned int block_dim)
{
    matmul<int>(A, B, C, n, block_dim);
}

__host__ void matmul_2(const float *A, const float *B, float *C, unsigned int n, unsigned int block_dim)
{
    matmul<float>(A, B, C, n, block_dim);
}

__host__ void matmul_3(const double *A, const double *B, double *C, unsigned int n, unsigned int block_dim)
{
    matmul<double>(A, B, C, n, block_dim);
}
