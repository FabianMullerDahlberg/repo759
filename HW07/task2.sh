#!/bin/bash
#SBATCH --partition=instruction
#SBATCH --job-name=task2
#SBATCH --output=task2.out
#SBATCH --error=task2.err
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --gpus-per-task=1
#SBATCH --time=00:10:00

module load nvidia/cuda/13.0.0 
nvcc task2.cu reduce.cu -Xcompiler -O3 -Xcompiler -Wall -Xptxas -O3 -std c++17 -o task2

for threads in 1024 256; do
    echo "threads_per_block=$threads"

    for ((i=10; i<=30; i++)); do
        n=$((2**i))
        echo "N=$n"
        ./task2 "$n" "$threads"
    done
done