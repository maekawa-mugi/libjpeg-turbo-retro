/*
 * PlayStation 2 Emotion Engine (R5900 MMI) integer JPEG quantizer.
 *
 * This follows the scalar reciprocal, correction and shift tables of
 * src/jcdctmgr.c exactly.  The whole-block kernel is in kernels-mmi.S;
 * unaligned or out-of-range blocks use the C loop below.
 *
 * SPDX-License-Identifier: Zlib
 */
#include "../jsimdint.h"
#include <stdint.h>

/* Quantize a whole block.  All pointers must be 16-byte aligned.  Returns
 * nonzero if a corrected magnitude exceeded 32767 or a shift was too small
 * for the kernel; the output is then undefined. */
EXTERN(int) jsimd_quantize_core_ps2mmi(JCOEFPTR coef_block, DCTELEM *divisors,
                                       DCTELEM *workspace);

HIDDEN void
jsimd_quantize_ps2mmi(JCOEFPTR coef_block, DCTELEM *divisors,
                      DCTELEM *workspace)
{
  int i;

  if ((((uintptr_t)coef_block | (uintptr_t)divisors |
        (uintptr_t)workspace) & 15) == 0 &&
      jsimd_quantize_core_ps2mmi(coef_block, divisors, workspace) == 0)
    return;

  for (i = 0; i < DCTSIZE2; i++) {
    int value = workspace[i];
    uint32_t product = (uint32_t)(value < 0 ? -value : value);

    product = (product + (uint16_t)divisors[i + DCTSIZE2]) *
              (uint16_t)divisors[i];
    product >>= divisors[i + DCTSIZE2 * 3] + 16;
    coef_block[i] = (JCOEF)(value < 0 ? -(int)product : (int)product);
  }
}
