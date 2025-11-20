#include <cuda_runtime.h>
#include <cstdio>
#include <cstdlib>

__global__ void add(float* out, float* arr1, float* arr2) {

	size_t idx = threadIdx.x;
	float f1 = arr1[idx];
	float f2 = arr2[idx];

	out[idx] = f1 + f2;
}


int main(int argc, char** argv) {

	const size_t ARRAY_SIZE = 128;
	const size_t NUM_THREADS = ARRAY_SIZE;
	const size_t ARRAY_BYTES = ARRAY_SIZE * sizeof(float);

	//generate the input arrays on the host
	float h_arr1[ARRAY_SIZE];
	float h_arr2[ARRAY_SIZE];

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

	clock_t start = clock();
	//launch the kernel
	add << <1, NUM_THREADS >> > (d_out, d_arr1, d_arr2);
	clock_t end = clock();

	//copy back the result array to the GPU
	float h_out[ARRAY_SIZE];
	cudaMemcpy(h_out, d_out, ARRAY_BYTES, cudaMemcpyDeviceToHost);

	//print out the resulting array
	for (size_t i = 0; i < ARRAY_SIZE; i++)
		printf("out[%d] = %.1f + %.1f = %.1f\n", i, h_arr1[i], h_arr2[i], h_out[i]);

	printf("Elapsed time on GPU: %lf\n", (double)(end - start) / CLOCKS_PER_SEC);
	//free GPU memory allocation
	cudaFree(d_arr1);
	cudaFree(d_arr2);
	cudaFree(d_out);

	d_arr1 = d_arr2 = d_out = NULL;

}

