/*
 * PlayStation 2 R5900 MMI YCbCr -> 8-bit RGB/RGBA pixel conversion.
 *
 * Use the exact IJG/libjpeg-turbo 16.16 fixed-point YCbCr coefficients
 * and rounding.  RGBX/BGRX/XBGR/XRGB use the 16-pixel kernels in
 * kernels-mmi.S; their reduced-precision constants give the same result
 * for every Y, Cb and Cr.  Three-byte output is scalar.
 *
 * SPDX-License-Identifier: Zlib
 */
#include "../jsimdint.h"
#include <stdint.h>
#include <string.h>

/* Identical coefficient rounding to build_ycc_rgb_table() in jdcolor.c.
 * signed right shift is arithmetic on the PS2 R5900 compiler.
 */
static INLINE void
convert_pixel(int y, int cb, int cr, short *r, short *g, short *b)
{
  cb -= 128;
  cr -= 128;
  *r = (short)(y + ((91881 * cr + 32768) >> 16));
  *g = (short)(y + ((-22554 * cb - 46802 * cr + 32768) >> 16));
  *b = (short)(y + ((116130 * cb + 32768) >> 16));
}

static INLINE JSAMPLE
clip_byte(int value)
{
  if (value < 0)
    return 0;
  if (value > 255)
    return 255;
  return (JSAMPLE)value;
}

static void
convert_rows(JDIMENSION width, JSAMPIMAGE input_buf, JDIMENSION input_row,
             JSAMPARRAY output_buf, int num_rows,
             int pixel_size, int red, int green, int blue, int alpha)
{
  int row;
  for (row = 0; row < num_rows; row++) {
    const JSAMPLE *yp = input_buf[0][input_row + row];
    const JSAMPLE *cbp = input_buf[1][input_row + row];
    const JSAMPLE *crp = input_buf[2][input_row + row];
    JSAMPLE *dst = output_buf[row];
    JDIMENSION col = 0;

    for (; col < width; col++) {
      short r, g, b;
      JSAMPLE *out = dst + col * (JDIMENSION)pixel_size;
      convert_pixel((int)yp[col], (int)cbp[col], (int)crp[col],
                    &r, &g, &b);
      out[red] = clip_byte(r);
      out[green] = clip_byte(g);
      out[blue] = clip_byte(b);
      if (alpha >= 0)
        out[alpha] = 255;
    }
  }
}

#define PS2_YCC_CONVERTER(name, size, red, green, blue, alpha) \
HIDDEN void \
name(JDIMENSION width, JSAMPIMAGE input_buf, JDIMENSION input_row, \
     JSAMPARRAY output_buf, int num_rows) \
{ \
  convert_rows(width, input_buf, input_row, output_buf, num_rows, \
               size, red, green, blue, alpha); \
}

PS2_YCC_CONVERTER(jsimd_ycc_rgb_convert_ps2mmi,
                  RGB_PIXELSIZE, RGB_RED, RGB_GREEN, RGB_BLUE, -1)
PS2_YCC_CONVERTER(jsimd_ycc_extrgb_convert_ps2mmi,
                  EXT_RGB_PIXELSIZE,
                  EXT_RGB_RED, EXT_RGB_GREEN, EXT_RGB_BLUE, -1)
PS2_YCC_CONVERTER(jsimd_ycc_extbgr_convert_ps2mmi,
                  EXT_BGR_PIXELSIZE,
                  EXT_BGR_RED, EXT_BGR_GREEN, EXT_BGR_BLUE, -1)

/* Convert blocks * 16 pixels.  The aligned kernels need all four pointers
 * to be 16-byte aligned.  rgbx writes 0xFF last, xrgb writes it first. */
typedef void (*ycc_kernel) (const JSAMPLE *y, const JSAMPLE *cb,
                            const JSAMPLE *cr, JSAMPLE *dst,
                            unsigned int blocks, const void *constants);
#define PS2_YCC_KERNEL(name) \
EXTERN(void) name(const JSAMPLE *y, const JSAMPLE *cb, const JSAMPLE *cr, \
                  JSAMPLE *dst, unsigned int blocks, const void *constants);
PS2_YCC_KERNEL(jsimd_ycc_rgbx_aligned_ps2mmi)
PS2_YCC_KERNEL(jsimd_ycc_rgbx_unaligned_ps2mmi)
PS2_YCC_KERNEL(jsimd_ycc_xrgb_aligned_ps2mmi)
PS2_YCC_KERNEL(jsimd_ycc_xrgb_unaligned_ps2mmi)
extern const int jconst_ycc_rgb_ps2mmi[], jconst_ycc_bgr_ps2mmi[];

static void
convert_rows4(JDIMENSION width, JSAMPIMAGE input_buf, JDIMENSION input_row,
              JSAMPARRAY output_buf, int num_rows, ycc_kernel aligned,
              ycc_kernel unaligned, const void *constants)
{
  unsigned int blocks = width / 16, tail = width % 16;
  JDIMENSION done = width - tail;

  for (; --num_rows >= 0; input_row++, output_buf++) {
    const JSAMPLE *y = input_buf[0][input_row];
    const JSAMPLE *cb = input_buf[1][input_row];
    const JSAMPLE *cr = input_buf[2][input_row];
    JSAMPLE *dst = *output_buf;

    if (blocks) {
      if ((((uintptr_t)y | (uintptr_t)cb | (uintptr_t)cr |
            (uintptr_t)dst) & 15) == 0)
        aligned(y, cb, cr, dst, blocks, constants);
      else
        unaligned(y, cb, cr, dst, blocks, constants);
    }
    if (tail) {
      /* Never read or write past the end of a row. */
      JSAMPLE in[3][16] __attribute__((aligned(16)));
      JSAMPLE out[64] __attribute__((aligned(16)));

      memcpy(in[0], y + done, tail);
      memcpy(in[1], cb + done, tail);
      memcpy(in[2], cr + done, tail);
      aligned(in[0], in[1], in[2], out, 1, constants);
      memcpy(dst + 4 * done, out, 4 * tail);
    }
  }
}

#define PS2_YCC_CONVERTER4(layout, order, constants) \
HIDDEN void \
jsimd_ycc_##layout##_convert_ps2mmi(JDIMENSION width, JSAMPIMAGE input_buf, \
                                    JDIMENSION input_row, \
                                    JSAMPARRAY output_buf, int num_rows) \
{ \
  convert_rows4(width, input_buf, input_row, output_buf, num_rows, \
                jsimd_ycc_##order##_aligned_ps2mmi, \
                jsimd_ycc_##order##_unaligned_ps2mmi, constants); \
}

/* The constants name the order of the color bytes from the high address
 * down for xrgb, hence the exchange there. */
PS2_YCC_CONVERTER4(extrgbx, rgbx, jconst_ycc_rgb_ps2mmi)
PS2_YCC_CONVERTER4(extbgrx, rgbx, jconst_ycc_bgr_ps2mmi)
PS2_YCC_CONVERTER4(extxbgr, xrgb, jconst_ycc_rgb_ps2mmi)
PS2_YCC_CONVERTER4(extxrgb, xrgb, jconst_ycc_bgr_ps2mmi)
