#include <cuda_runtime.h>
#include <cstdio>
#include <cstdlib>

__global__ void add(float* arr1, float* arr2, float* out, size_t N) {

	size_t idx = blockIdx.x * blockDim.x + threadIdx.x;

	if (idx < N) {
		float f1 = arr1[idx];
		float f2 = arr2[idx];

		out[idx] = f1 + f2;
	}
}


int main(int argc, char** argv) {

	const unsigned long long ARRAY_SIZE = 100000;
	const unsigned long long ARRAY_BYTES = ARRAY_SIZE * sizeof(float);

	//generate the input arrays on the host
	float* h_arr1 = (float*)malloc(ARRAY_BYTES); //cambiar de memoria estatica a memoria dinamica
	float* h_arr2 = (float*)malloc(ARRAY_BYTES);

	for (size_t i = 0; i < ARRAY_SIZE; i++) {
		h_arr1[i] = rand() % 10;
		h_arr2[i] = rand() % 10;
	}

	//declare GPU memory pointers
	float* d_arr1;
	float* d_arr2;
	float* d_out;

	//Allocate GPU memory
	cudaMalloc(&d_arr1, ARRAY_BYTES);
	cudaMalloc(&d_arr2, ARRAY_BYTES);
	cudaMalloc(&d_out, ARRAY_BYTES);

	//Transfer the arrays to the GPU memory
	cudaMemcpy(d_arr1, h_arr1, ARRAY_BYTES, cudaMemcpyHostToDevice);
	cudaMemcpy(d_arr2, h_arr2, ARRAY_BYTES, cudaMemcpyHostToDevice);

	//launch the kernel
	clock_t start = clock();
	const size_t THREADS_PER_BLOCK = 256; // 128, 256, 512, 1024
	const size_t BLOCKS_PER_GRID = ceil((float)ARRAY_SIZE / THREADS_PER_BLOCK);
	add << <BLOCKS_PER_GRID, THREADS_PER_BLOCK >> > (d_arr1, d_arr2, d_out, ARRAY_SIZE);
	clock_t end = clock();

	//copy back the result array to the GPU
	float* h_out = (float*)malloc(ARRAY_BYTES);;
	cudaMemcpy(h_out, d_out, ARRAY_BYTES, cudaMemcpyDeviceToHost);

	//print out the resulting array
	for (size_t i = 0; i < ARRAY_SIZE; i++)
		printf("out[%d] = %.1f + %.1f = %.1f\n", i, h_arr1[i], h_arr2[i], h_out[i]);
	

	//print out the time on GPU
	printf("Elapsed time on GPU: %lf\n", (double)(end - start) / CLOCKS_PER_SEC);

	//free GPU memory allocation
	cudaFree(d_arr1);
	cudaFree(d_arr2);
	cudaFree(d_out);

	//free CPU
	free(h_arr1);
	free(h_arr2);
	free(h_out);

	d_arr1 = d_arr2 = d_out = NULL;

}

