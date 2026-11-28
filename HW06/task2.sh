#!/bin/bash
#SBATCH --partition=instruction
#SBATCH --job-name=task2
#SBATCH --output=task2_%j.out
#SBATCH --error=task2_%j.err
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --gpus-per-task=1
#SBATCH --time=00:10:00

module load nvidia/cuda/13.0.0 
nvcc task2.cu stencil.cu -Xcompiler -O3 -Xcompiler -Wall -Xptxas -O3 -std c++17 -o task2

echo "n,time_ms"

for ((i=10; i<=29; i++)); do
    n=$((2**i))
    result=$(./task2 "$n" 128 1024)
    time_ms=$(echo "$result" | tail -n 1)
    echo "$n,$time_ms"
done