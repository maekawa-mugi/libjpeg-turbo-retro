/*
 * Plain chroma upsampling for the PlayStation 2 Emotion Engine (R5900 MMI).
 *
 * SPDX-License-Identifier: Zlib
 *
 * This software is provided 'as-is', without any express or implied
 * warranty.  Permission is granted to use, modify, and redistribute it.
 */

#include "../jsimdint.h"
#include <stdint.h>

/* Expand blocks * 64 source samples.  All pointers 16-byte aligned. */
EXTERN(void) jsimd_h2v1_upsample_core_ps2mmi(const JSAMPLE *src,
                                             JSAMPLE *dst, JSAMPLE *unused,
                                             unsigned int blocks);
EXTERN(void) jsimd_h2v2_upsample_core_ps2mmi(const JSAMPLE *src,
                                             JSAMPLE *dst0, JSAMPLE *dst1,
                                             unsigned int blocks);

/*
 * One horizontal expansion feeds two output rows for h2v2 sampling.
 * Reuse the expanded MMI registers instead of reading the first row back
 * via memcpy.  The caller guarantees 16-byte alignment for all pointers.
 */
static void
expand16_pair_mmi(const JSAMPLE *src, JSAMPLE *dst0, JSAMPLE *dst1)
{
  __asm__ volatile(
    ".set push\n\t"
    ".set noreorder\n\t"
    "lq $8, 0(%0)\n\t"
    "pextlb $9, $8, $8\n\t"
    "pextub $10, $8, $8\n\t"
    "sq $9, 0(%1)\n\t"
    "sq $10, 16(%1)\n\t"
    "sq $9, 0(%2)\n\t"
    "sq $10, 16(%2)\n\t"
    ".set pop\n\t"
    :
    : "r" (src), "r" (dst0), "r" (dst1)
    : "$8", "$9", "$10", "memory");
}

/* Finish a row pair from an even column on; dst0 may equal dst1.  Write
 * exactly width bytes, including odd-width images.  No reads beyond
 * ceil(width / 2) input samples and no writes into JPEG's row padding. */
static __attribute__((noinline)) void
expand_tail(JDIMENSION col, JDIMENSION width, const JSAMPLE *src,
            JSAMPLE *dst0, JSAMPLE *dst1)
{
  if ((((uintptr_t)src | (uintptr_t)dst0 | (uintptr_t)dst1) & 15) == 0) {
    /* width - col >= 32 implies at least 16 source samples exist. */
    for (; width - col >= 32; col += 32)
      expand16_pair_mmi(src + col / 2, dst0 + col, dst1 + col);
  }
  for (; col < width; col++)
    dst0[col] = dst1[col] = src[col / 2];
}

HIDDEN void
jsimd_h2v1_upsample_ps2mmi(int max_v_samp_factor, JDIMENSION output_width,
                           JSAMPARRAY input_data,
                           JSAMPARRAY *output_data_ptr)
{
  JSAMPARRAY output_data = *output_data_ptr;
  unsigned int blocks = output_width / 128;
  int row;

  for (row = 0; row < max_v_samp_factor; row++) {
    const JSAMPLE *src = input_data[row];
    JSAMPLE *dst = output_data[row];
    JDIMENSION col = 0;

    if (blocks && (((uintptr_t)src | (uintptr_t)dst) & 15) == 0) {
      jsimd_h2v1_upsample_core_ps2mmi(src, dst, dst, blocks);
      col = blocks * 128;
    }
    if (col != output_width)
      expand_tail(col, output_width, src, dst, dst);
  }
}

HIDDEN void
jsimd_h2v2_upsample_ps2mmi(int max_v_samp_factor, JDIMENSION output_width,
                           JSAMPARRAY input_data,
                           JSAMPARRAY *output_data_ptr)
{
  JSAMPARRAY output_data = *output_data_ptr;
  unsigned int blocks = output_width / 128;
  int inrow, outrow;

  for (inrow = outrow = 0; outrow + 1 < max_v_samp_factor;
       inrow++, outrow += 2) {
    const JSAMPLE *src = input_data[inrow];
    JSAMPLE *dst0 = output_data[outrow];
    JSAMPLE *dst1 = output_data[outrow + 1];
    JDIMENSION col = 0;

    if (blocks &&
        (((uintptr_t)src | (uintptr_t)dst0 | (uintptr_t)dst1) & 15) == 0) {
      jsimd_h2v2_upsample_core_ps2mmi(src, dst0, dst1, blocks);
      col = blocks * 128;
    }
    if (col != output_width)
      expand_tail(col, output_width, src, dst0, dst1);
  }
}
