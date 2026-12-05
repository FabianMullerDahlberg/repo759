#!/bin/bash
#SBATCH --partition=instruction
#SBATCH --job-name=task1_c
#SBATCH --output=task1_c.out
#SBATCH --error=task1_c.err
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --gpus-per-task=1
#SBATCH --time=08:00:00

module load nvidia/cuda/13.0.0
nvcc task1.cu matmul.cu -Xcompiler -O3 -Xcompiler -Wall -Xptxas -O3 -std c++17 -o task1

for ((b=1; b<=32; b++)); do
    echo "n=16384, block_dim=$b"
    ./task1 16384 "$b"
done