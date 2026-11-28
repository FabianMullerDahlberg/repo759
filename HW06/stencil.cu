__global__ void stencil_kernel(const float* image, const float* mask, float* output, unsigned int n, unsigned int R) {
    extern __shared__ float shared[];

    unsigned int tid = threadIdx.x;
    unsigned int idx = blockIdx.x * blockDim.x + tid;

    float* s_mask = shared;
    float* s_image = s_mask + (2 * R + 1);
    float* s_output = s_image + (blockDim.x + 2 * R);

    if (tid < 2 * R + 1) {
        s_mask[tid] = mask[tid];
    }

    s_image[tid + R] = (idx < n) ? image[idx] : 1.0f;

    if (tid < R) {
        long long left = (long long)idx - R;
        unsigned int right = idx + blockDim.x;

        s_image[tid] = (left >= 0 && left < n) ? image[left] : 1.0f;
        s_image[tid + blockDim.x + R] = (right < n) ? image[right] : 1.0f;
    }

    __syncthreads();

    if (idx < n) {
        float sum = 0.0f;
        for (unsigned int k = 0; k < 2 * R + 1; k++)
            sum += s_image[tid + k] * s_mask[k];

        s_output[tid] = sum;
        output[idx] = s_output[tid];
    }
}

__host__ void stencil(const float* image, const float* mask, float* output, unsigned int n, unsigned int R, unsigned int threads_per_block) {
    unsigned int blocks = (n + threads_per_block - 1) / threads_per_block;
    size_t shared_bytes = (2 * threads_per_block + 4 * R + 1) * sizeof(float);
    stencil_kernel<<<blocks, threads_per_block, shared_bytes>>>(image, mask, output, n, R);
    cudaDeviceSynchronize();
}
