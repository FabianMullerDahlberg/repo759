#!/bin/bash
#SBATCH --partition=instruction
#SBATCH --job-name=task1_b
#SBATCH --output=task1_b.out
#SBATCH --error=task1_b.err
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --gpus-per-task=1
#SBATCH --time=00:10:00

module load nvidia/cuda
nvcc task1.cu matmul.cu -Xcompiler -O3 -Xcompiler -Wall -Xptxas -O3 -std c++17 -o task1

for ((i=5; i<=14; i++)); do
    n=$((2**i))
    echo "n=$n, block_dim=16"
    ./task1 "$n" 16
done