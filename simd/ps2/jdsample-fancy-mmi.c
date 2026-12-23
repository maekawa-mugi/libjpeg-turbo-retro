/*
 * Fancy (triangle-filter) chroma upsampling on the PlayStation 2 EE.
 *
 * The 128-bit MMI kernels are in kernels-mmi.S.
 * R5900 MMI and Loongson MMI are different instruction sets.
 *
 * SPDX-License-Identifier: Zlib
 */
#include "../jsimdint.h"
#include <stdint.h>
#include <string.h>

/*
 * Expand blocks * 16 samples to twice as many.  Sources may be unaligned,
 * destinations must be 16-byte aligned.  h2v1 reads src[-1] and one sample
 * past the last block; h2v2 reads src[-1] and up to 15 samples past it.
 *
 * h2v1:  dst[2*i]   = (3*src[i] + src[i-1] + 1) >> 2
 *        dst[2*i+1] = (3*src[i] + src[i+1] + 2) >> 2
 * h2v2:  the same with column sums 3*near[i] + far[i], biases 8 and 7, >> 4
 */
EXTERN(void) jsimd_h2v1_fancy_upsample_core_ps2mmi(const JSAMPLE *src,
                                                   JSAMPLE *dst,
                                                   unsigned int blocks);
EXTERN(void) jsimd_h2v2_fancy_upsample_core_ps2mmi(const JSAMPLE *near,
                                                   const JSAMPLE *above,
                                                   const JSAMPLE *below,
                                                   JSAMPLE *dst0,
                                                   JSAMPLE *dst1,
                                                   unsigned int blocks);

/* Blocks whose reads stay inside the row are expanded in place.  The rest
 * goes through a copy with replicated edge samples, which yields the IJG
 * special cases for the first and last column. */
#define EDGE  16

static void
copy_with_edges(JSAMPLE *copy, const JSAMPLE *src, JDIMENSION start,
                JDIMENSION count, JDIMENSION width)
{
  copy[EDGE - 1] = src[start ? start - 1 : 0];
  memcpy(copy + EDGE, src + start, count);
  memset(copy + EDGE + count, src[width - 1], EDGE);
}

HIDDEN void
jsimd_h2v1_fancy_upsample_ps2mmi(int max_v_samp_factor,
                                 JDIMENSION downsampled_width,
                                 JSAMPARRAY input_data,
                                 JSAMPARRAY *output_data_ptr)
{
  JSAMPARRAY output_data = *output_data_ptr;
  JDIMENSION width = downsampled_width;
  int row;

  for (row = 0; row < max_v_samp_factor; row++) {
    const JSAMPLE *src = input_data[row];
    JSAMPLE *dst = output_data[row];
    JDIMENSION col = 0;

    if (width > 16 && ((uintptr_t)dst & 15) == 0) {
      unsigned int blocks = (width - 1) / 16;

      jsimd_h2v1_fancy_upsample_core_ps2mmi(src, dst, blocks);
      dst[0] = src[0];
      col = blocks * 16;
    }
    while (col < width) {
      JSAMPLE in[EDGE + 16 + EDGE] __attribute__((aligned(16)));
      JSAMPLE out[32] __attribute__((aligned(16)));
      JDIMENSION count = width - col < 16 ? width - col : 16;

      copy_with_edges(in, src, col, count, width);
      if (col + count < width)
        in[EDGE + count] = src[col + count];
      jsimd_h2v1_fancy_upsample_core_ps2mmi(in + EDGE, out, 1);
      memcpy(dst + 2 * col, out, 2 * count);
      col += count;
    }
  }
}

HIDDEN void
jsimd_h2v2_fancy_upsample_ps2mmi(int max_v_samp_factor,
                                 JDIMENSION downsampled_width,
                                 JSAMPARRAY input_data,
                                 JSAMPARRAY *output_data_ptr)
{
  JSAMPARRAY output_data = *output_data_ptr;
  JDIMENSION width = downsampled_width;
  int inrow, outrow;

  for (inrow = outrow = 0; outrow + 1 < max_v_samp_factor;
       inrow++, outrow += 2) {
    const JSAMPLE *near = input_data[inrow];
    const JSAMPLE *above = input_data[inrow - 1];
    const JSAMPLE *below = input_data[inrow + 1];
    JSAMPLE *dst0 = output_data[outrow];
    JSAMPLE *dst1 = output_data[outrow + 1];
    JDIMENSION col = 0;

    if (width > 30 && (((uintptr_t)dst0 | (uintptr_t)dst1) & 15) == 0) {
      unsigned int blocks = (width - 15) / 16;

      jsimd_h2v2_fancy_upsample_core_ps2mmi(near, above, below, dst0, dst1,
                                            blocks);
      dst0[0] = (JSAMPLE)((4 * (3 * near[0] + above[0]) + 8) >> 4);
      dst1[0] = (JSAMPLE)((4 * (3 * near[0] + below[0]) + 8) >> 4);
      col = blocks * 16;
    }
    while (col < width) {
      JSAMPLE in[3][EDGE + 32 + EDGE] __attribute__((aligned(16)));
      JSAMPLE out[2][64] __attribute__((aligned(16)));
      JDIMENSION count = width - col < 32 ? width - col : 32;
      /* With more to come, keep only the block whose right-hand neighbors
       * were copied. */
      JDIMENSION done = width - col > 32 ? 16 : count;

      copy_with_edges(in[0], near, col, count, width);
      copy_with_edges(in[1], above, col, count, width);
      copy_with_edges(in[2], below, col, count, width);
      jsimd_h2v2_fancy_upsample_core_ps2mmi(in[0] + EDGE, in[1] + EDGE,
                                            in[2] + EDGE, out[0], out[1],
                                            (done + 15) / 16);
      memcpy(dst0 + 2 * col, out[0], 2 * done);
      memcpy(dst1 + 2 * col, out[1], 2 * done);
      col += done;
    }
  }
}
