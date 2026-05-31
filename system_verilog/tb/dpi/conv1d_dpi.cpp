#include "svdpi.h"

#include <cstdint>
#include <cstdio>

namespace {

constexpr int kInputLen = 276;
constexpr int kKernelOutChannels = 4;
constexpr int kKernelLen = 21;
constexpr int kOutputLen = 256;
constexpr int kRtlOutputShift = 5;

// Converts an SV open array handle into a raw int pointer. The SV side passes
// fixed-size unpacked int arrays, which are contiguous for this DPI use case.
int *array_ptr(const svOpenArrayHandle handle) {
    return static_cast<int *>(svGetArrayPtr(handle));
}

// Validates output channel/index arguments before indexing the flattened
// reference arrays.
bool check_common_args(const int out_ch, const int out_idx) {
    if (out_ch < 0 || out_ch >= kKernelOutChannels) {
        std::fprintf(stderr, "conv1d_dpi: out_ch=%d is outside [0,%d)\n",
                     out_ch, kKernelOutChannels);
        return false;
    }

    if (out_idx < 0 || out_idx >= kOutputLen) {
        std::fprintf(stderr, "conv1d_dpi: out_idx=%d is outside [0,%d)\n",
                     out_idx, kOutputLen);
        return false;
    }

    return true;
}

// Computes the unshifted layer1 Conv1 MAC for one output channel and one
// output sample. Kernel layout is flattened as kernel[out_ch * 21 + tap].
std::int64_t conv1_raw_acc(const int *input, const int *kernel,
                           const int out_ch, const int out_idx) {
    std::int64_t acc = 0;

    for (int tap = 0; tap < kKernelLen; ++tap) {
        const int input_word = input[out_idx + tap];
        const int kernel_word = kernel[(out_ch * kKernelLen) + tap];
        acc += static_cast<std::int64_t>(input_word) * kernel_word;
    }

    return acc;
}

// Implements a two's-complement arithmetic right shift. This avoids relying on
// compiler-specific behavior for negative signed right shifts in C++.
std::int64_t arithmetic_shift_right(const std::int64_t value, const int shift) {
    if (value >= 0) {
        return value >> shift;
    }

    // Match two's-complement arithmetic right shift without relying on
    // implementation-defined C++ behavior for negative signed shifts.
    const std::int64_t divisor = static_cast<std::int64_t>(1) << shift;
    return -(((-value) + divisor - 1) / divisor);
}

}  // namespace

// Returns the expected RTL output BRAM word for mode1/layer1 Conv1. This
// intentionally matches myip_v1_0.v mode1 behavior: bram_dina1 = OutData[36:5].
extern "C" int conv1d_layer1_rtl_word(const svOpenArrayHandle input_h,
                                      const svOpenArrayHandle kernel_h,
                                      const int out_ch,
                                      const int out_idx) {
    int *input = array_ptr(input_h);
    int *kernel = array_ptr(kernel_h);

    if (input == nullptr || kernel == nullptr) {
        std::fprintf(stderr, "conv1d_dpi: null SV open array pointer\n");
        return 0;
    }

    if (!check_common_args(out_ch, out_idx)) {
        return 0;
    }

    // Matches RTL mode1 BRAM write: bram_dina1 = OutData[36:5].
    const std::int64_t acc = conv1_raw_acc(input, kernel, out_ch, out_idx);
    return static_cast<int>(arithmetic_shift_right(acc, kRtlOutputShift));
}

// Returns an optional C-reference style result for layer1 Conv1 with bias and
// ReLU applied after the shifted MAC. Use this when checking the algorithmic
// reference model rather than the current raw RTL output.
extern "C" int conv1d_layer1_ref_relu_word(const svOpenArrayHandle input_h,
                                           const svOpenArrayHandle kernel_h,
                                           const svOpenArrayHandle bias_h,
                                           const int out_ch,
                                           const int out_idx) {
    int *input = array_ptr(input_h);
    int *kernel = array_ptr(kernel_h);
    int *bias = array_ptr(bias_h);

    if (input == nullptr || kernel == nullptr || bias == nullptr) {
        std::fprintf(stderr, "conv1d_dpi: null SV open array pointer\n");
        return 0;
    }

    if (!check_common_args(out_ch, out_idx)) {
        return 0;
    }

    // Optional C-reference style result: shifted MAC + bias + ReLU.
    // Bias is expected to already use the same integer scale as the shifted MAC.
    std::int64_t acc = conv1_raw_acc(input, kernel, out_ch, out_idx);
    acc = arithmetic_shift_right(acc, kRtlOutputShift) + bias[out_ch];

    if (acc < 0) {
        acc = 0;
    }

    return static_cast<int>(acc);
}

// Reports the mode1 input vector length expected by this DPI model.
extern "C" int conv1d_layer1_input_len() {
    return kInputLen;
}

// Reports the number of taps in each mode1 layer1 Conv1 filter.
extern "C" int conv1d_layer1_kernel_len() {
    return kKernelLen;
}

// Reports the number of output samples per output channel.
extern "C" int conv1d_layer1_output_len() {
    return kOutputLen;
}

// Reports the number of mode1 layer1 output channels.
extern "C" int conv1d_layer1_output_channels() {
    return kKernelOutChannels;
}
