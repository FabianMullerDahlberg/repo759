#!/bin/bash
#SBATCH --partition=instruction
#SBATCH --job-name=task1
#SBATCH --output=task1_%j.out
#SBATCH --error=task1_%j.err
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --gpus-per-task=1
#SBATCH --time=00:10:00

module load nvidia/cuda/13.0.0 
nvcc task1.cu matmul.cu -Xcompiler -O3 -Xcompiler -Wall -Xptxas -O3 -std c++17 -o task1

echo "n,time_ms"

for ((i=5; i<=14; i++)); do
    n=$((2**i))
    result=$(./task1 "$n" 1024)
    time_ms=$(echo "$result" | tail -n 1)
    echo "$n,$time_ms"
done