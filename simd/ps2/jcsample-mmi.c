/*
 * Plain 2:1 downsampling for the PlayStation 2 Emotion Engine (R5900).
 *
 * The 128-bit MMI kernels in kernels-mmi.S handle 32 output samples per
 * iteration.  IJG alternating rounding biases are preserved.  Unaligned
 * rows and row ends go through small aligned buffers.
 *
 * SPDX-License-Identifier: Zlib
 */
#include "../jsimdint.h"
#include <stdint.h>
#include <string.h>

/* Produce blocks * 32 output samples.  All pointers 16-byte aligned. */
EXTERN(void) jsimd_h2v1_downsample_core_ps2mmi(const JSAMPLE *src,
                                               const JSAMPLE *unused,
                                               JSAMPLE *dst,
                                               unsigned int blocks);
EXTERN(void) jsimd_h2v2_downsample_core_ps2mmi(const JSAMPLE *src0,
                                               const JSAMPLE *src1,
                                               JSAMPLE *dst,
                                               unsigned int blocks);

/* The IJG scalar downsampler replicates the last input sample to the
 * padded MCU width *before* averaging.  Preserve this behavior, including
 * padded columns in the output that are subsequently encoded. */
static void
pad_right(JSAMPARRAY input, int rows, JDIMENSION width,
          JDIMENSION padded_width)
{
  int row;
  if (width >= padded_width)
    return;
  for (row = 0; row < rows; row++) {
    JSAMPLE value = input[row][width - 1];
    JDIMENSION col;
    for (col = width; col < padded_width; col++)
      input[row][col] = value;
  }
}

static INLINE void
downsample_rows(JDIMENSION image_width, int max_v_samp_factor,
                JDIMENSION v_samp_factor, JDIMENSION width_in_blocks,
                JSAMPARRAY input_data, JSAMPARRAY output_data, int vertical)
{
  JDIMENSION cols = width_in_blocks * DCTSIZE;
  int row;
  pad_right(input_data, max_v_samp_factor, image_width, cols * 2);

  for (row = 0; row < (int)v_samp_factor; row++) {
    const JSAMPLE *src0 = input_data[vertical * row];
    const JSAMPLE *src1 = input_data[vertical * row + vertical - 1];
    JSAMPLE *dst = output_data[row];
    JDIMENSION col = 0;

    if (cols >= 32 &&
        (((uintptr_t)src0 | (uintptr_t)src1 | (uintptr_t)dst) & 15) == 0) {
      if (vertical == 1)
        jsimd_h2v1_downsample_core_ps2mmi(src0, src1, dst, cols / 32);
      else
        jsimd_h2v2_downsample_core_ps2mmi(src0, src1, dst, cols / 32);
      col = cols & ~(JDIMENSION)31;
    }
    while (col < cols) {
      JSAMPLE in[2][64] __attribute__((aligned(16)));
      JSAMPLE out[32] __attribute__((aligned(16)));
      JDIMENSION count = cols - col < 32 ? cols - col : 32;

      memcpy(in[0], src0 + 2 * col, 2 * count);
      if (vertical == 1) {
        jsimd_h2v1_downsample_core_ps2mmi(in[0], in[0], out, 1);
      } else {
        memcpy(in[1], src1 + 2 * col, 2 * count);
        jsimd_h2v2_downsample_core_ps2mmi(in[0], in[1], out, 1);
      }
      memcpy(dst + col, out, count);
      col += count;
    }
  }
}

HIDDEN void
jsimd_h2v1_downsample_ps2mmi(JDIMENSION image_width, int max_v_samp_factor,
                             JDIMENSION v_samp_factor,
                             JDIMENSION width_in_blocks, JSAMPARRAY input_data,
                             JSAMPARRAY output_data)
{
  downsample_rows(image_width, max_v_samp_factor, v_samp_factor,
                  width_in_blocks, input_data, output_data, 1);
}

HIDDEN void
jsimd_h2v2_downsample_ps2mmi(JDIMENSION image_width, int max_v_samp_factor,
                             JDIMENSION v_samp_factor,
                             JDIMENSION width_in_blocks, JSAMPARRAY input_data,
                             JSAMPARRAY output_data)
{
  downsample_rows(image_width, max_v_samp_factor, v_samp_factor,
                  width_in_blocks, input_data, output_data, 2);
}
