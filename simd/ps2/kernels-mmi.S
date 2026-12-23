/*
 * R5900 MMI inner loops for the PlayStation 2 Emotion Engine.
 *
 * Instructions are ordered for the two EE pipes: a 128-bit MMI operation
 * pairs only with a load, store or branch, and PMULTH/PMADDH/PHMADH results
 * are read four cycles later.  Keep that in mind when editing.
 *
 * n32 ABI; only the lower 64 bits of $16-$23 and $30 are preserved.
 * Prototypes and alignment rules are next to the C callers.
 * The IDCT follows the IJG algorithm in src/jidctint.c.
 *
 * SPDX-License-Identifier: IJG AND Zlib
 */
    .set noreorder
    .set noat
    .text

    .p2align 6
    .globl jsimd_idct_islow_core_ps2mmi
    .ent jsimd_idct_islow_core_ps2mmi
jsimd_idct_islow_core_ps2mmi:
    lui $24, %hi(jconst_idct_islow_ps2mmi)
    lq $8, 0($5)
    addiu $24, $24, %lo(jconst_idct_islow_ps2mmi)
    lq $3, 0($4)
    addiu $29, $29, -80
    lq $12, 64($5)
    pmulth $0, $8, $3
    lq $13, 80($5)
    lq $14, 96($5)
    nop
    por $2, $12, $13
    lq $15, 112($5)
    lq $9, 16($5)
    nop
    por $3, $14, $15
    lq $10, 32($5)
    por $2, $2, $3
    lq $11, 48($5)
    pcpyud $3, $2, $2
    or $2, $2, $3
    bnez $2, 5f
    pmfhl.sh $8             /* row 0 dequantized */
    por $25, $8, $9
    por $3, $10, $11
    por $25, $25, $3
    pcpyud $25, $25, $25
    dsrl $3, $8, 16
    or $2, $9, $10
    bnez $25, 4f
    or $3, $3, $11
    or $2, $2, $3
    beqz $2, 3f
    nop
    lq $3, 32($4)
    pextlh $12, $8, $0
    lq $13, 16($4)
    psraw $12, $12, 3
    lq $14, 272($24)
    pmulth $0, $10, $3
    lq $3, 0($24)
    pabsh $8, $8
    lq $10, 256($24)
    lq $15, 48($4)
    paddw $3, $12, $3
    pmfhl.sh $12
    sd $16, 0($29)
    pextlh $25, $12, $12
    phmadh $14, $25, $14
    pabsh $12, $12
    phmadh $10, $25, $10
    paddsh $8, $8, $12
    lq $12, 288($24)
    pmulth $0, $9, $13
    lq $9, 304($24)
    paddw $13, $3, $14
    psubw $14, $3, $14
    lq $25, 80($24)
    psubw $1, $3, $10
    pmfhl.sh $4
    pmulth $0, $11, $15
    paddw $3, $3, $10
    lq $10, 320($24)
    pabsh $11, $4
    paddsh $8, $8, $11
    pmfhl.sh $11
    pextlh $15, $11, $4
    lq $4, 336($24)
    phmadh $12, $15, $12
    pabsh $11, $11
    phmadh $9, $15, $9
    paddsh $8, $8, $11
    psubw $11, $3, $12
    paddw $3, $3, $12
    psraw $3, $3, 11
    psraw $11, $11, 11
    phmadh $10, $15, $10
    paddw $12, $13, $9
    psubw $9, $13, $9
    phmadh $13, $15, $4
    paddw $15, $14, $10
    psraw $12, $12, 11
    psubw $10, $14, $10
    psraw $9, $9, 11
    psraw $14, $15, 11
    paddw $15, $1, $13
    psraw $10, $10, 11
    psubw $13, $1, $13
    psraw $15, $15, 11
    psraw $13, $13, 11
    pcgth $2, $8, $25
    lq $8, 256($24)
    pextuw $25, $12, $3
    lq $1, 224($24)
    pextlw $3, $12, $3
    lq $12, 272($24)
    pextuw $4, $15, $14
    lq $5, 288($24)
    pextlw $14, $15, $14
    pcpyud $15, $3, $14
    lq $16, 304($24)
    pcpyld $3, $14, $3
    pcpyld $14, $4, $25
    pcpyud $25, $25, $4
    psllw $3, $3, 13
    lq $4, 320($24)
    phmadh $8, $14, $8
    paddw $3, $3, $1
    phmadh $12, $14, $12
    lq $14, 336($24)
    pinteh $15, $25, $15
    paddw $25, $3, $8
    phmadh $1, $15, $5
    psubw $5, $3, $12
    paddw $12, $3, $12
    psubw $3, $3, $8
    phmadh $8, $15, $16
    psubw $16, $25, $1
    paddw $25, $25, $1
    psraw $1, $16, 12
    phmadh $4, $15, $4
    paddw $16, $12, $8
    psubw $8, $12, $8
    psraw $12, $25, 12
    psraw $25, $16, 12
    psraw $8, $8, 12
    phmadh $14, $15, $14
    paddw $15, $5, $4
    psubw $4, $5, $4
    psraw $15, $15, 12
    paddw $5, $3, $14
    psraw $4, $4, 12
    psubw $3, $3, $14
    psraw $3, $3, 12
    psraw $14, $5, 12
    pinteh $12, $25, $12
    lq $25, 240($24)
    paddsh $12, $12, $12
    lw $5, 0($6)
    paddsh $12, $12, $12
    pinteh $14, $14, $15
    paddsh $14, $14, $14
    psrlh $12, $12, 8
    pinteh $3, $4, $3
    lw $15, 4($6)
    paddsh $3, $3, $3
    paddsh $14, $14, $14
    psrlh $14, $14, 8
    pinteh $8, $1, $8
    lq $1, 240($24)
    paddsh $3, $3, $3
    psrlh $3, $3, 8
    paddsh $8, $8, $8
    lw $4, 8($6)
    paddsh $8, $8, $8
    psrlh $8, $8, 8
    ppacb $3, $8, $3
    ppacb $8, $14, $12
    pinth $8, $8, $8
    lw $12, 12($6)
    pinth $3, $3, $3
    pextlw $14, $3, $8
    pextuw $16, $10, $13
    pextuw $3, $3, $8
    pxor $8, $14, $25
    pextuw $14, $11, $9
    addu $25, $5, $7
    pextlw $10, $10, $13
    sdl $8, 7($25)
    pextlw $9, $11, $9
    sdr $8, 0($25)
    pcpyld $11, $14, $16
    pcpyud $8, $8, $8
    lq $13, 224($24)
    pcpyud $25, $10, $9
    lq $5, 272($24)
    pxor $3, $3, $1
    lq $1, 256($24)
    pcpyld $9, $9, $10
    pcpyud $10, $16, $14
    addu $14, $15, $7
    addu $15, $4, $7
    psllw $9, $9, 13
    sdl $8, 7($14)
    phmadh $1, $11, $1
    sdr $8, 0($14)
    paddw $8, $9, $13
    sdr $3, 0($15)
    phmadh $9, $11, $5
    sdl $3, 7($15)
    pcpyud $3, $3, $3
    lq $11, 288($24)
    addu $12, $12, $7
    lq $13, 304($24)
    pinteh $10, $10, $25
    lq $14, 320($24)
    paddw $15, $8, $1
    lq $25, 336($24)
    psubw $1, $8, $1
    sdl $3, 7($12)
    phmadh $11, $10, $11
    sdr $3, 0($12)
    psubw $3, $8, $9
    paddw $8, $8, $9
    phmadh $9, $10, $13
    psubw $12, $15, $11
    paddw $11, $15, $11
    psraw $11, $11, 12
    phmadh $13, $10, $14
    psraw $12, $12, 12
    psubw $14, $8, $9
    paddw $8, $8, $9
    phmadh $9, $10, $25
    psraw $10, $14, 12
    psraw $8, $8, 12
    paddw $14, $3, $13
    psubw $3, $3, $13
    paddw $13, $1, $9
    psraw $3, $3, 12
    psraw $14, $14, 12
    psubw $9, $1, $9
    psraw $13, $13, 12
    psraw $9, $9, 12
    lq $15, 240($24)
    pinteh $8, $8, $11
    paddsh $8, $8, $8
    lw $11, 16($6)
    paddsh $8, $8, $8
    psrlh $8, $8, 8
    pinteh $13, $13, $14
    paddsh $13, $13, $13
    pinteh $10, $12, $10
    lw $12, 20($6)
    pinteh $3, $3, $9
    paddsh $3, $3, $3
    paddsh $9, $13, $13
    psrlh $9, $9, 8
    paddsh $10, $10, $10
    lq $13, 240($24)
    paddsh $10, $10, $10
    paddsh $3, $3, $3
    psrlh $3, $3, 8
    psrlh $10, $10, 8
    lw $14, 24($6)
    ppacb $8, $9, $8
    pinth $8, $8, $8
    lw $9, 28($6)
    ppacb $3, $10, $3
    pinth $3, $3, $3
    pextlw $10, $3, $8
    pextuw $3, $3, $8
    pxor $8, $10, $15
    addu $10, $11, $7
    ld $16, 0($29)
    pcpyud $11, $8, $8
    sdr $8, 0($10)
    addu $12, $12, $7
    sdl $8, 7($10)
    pxor $3, $3, $13
    sdr $11, 0($12)
    sdl $11, 7($12)
    addu $8, $14, $7
    sdl $3, 7($8)
    pcpyud $10, $3, $3
    sdr $3, 0($8)
    addu $3, $9, $7
    sdl $10, 7($3)
    sdr $10, 0($3)
    pcpyud $3, $2, $2
    addiu $29, $29, 80
    jr $31
    or $2, $2, $3
    .p2align 3
4:
    lq $3, 32($4)
    pextlh $12, $8, $0
    lq $13, 0($24)
    pextuh $14, $8, $0
    pmulth $0, $10, $3
    lq $3, 256($24)
    lq $10, 272($24)
    psraw $12, $12, 3
    lq $15, 0($24)
    paddw $12, $12, $13
    pabsh $8, $8
    sd $16, 0($29)
    lq $13, 256($24)
    pmfhl.sh $25
    lq $1, 272($24)
    pextlh $5, $25, $25
    pextuh $16, $25, $25
    sd $17, 8($29)
    phmadh $10, $5, $10
    sd $18, 16($29)
    psraw $14, $14, 3
    sd $19, 24($29)
    phmadh $3, $5, $3
    sd $20, 32($29)
    paddw $14, $14, $15
    sd $21, 40($29)
    psubw $15, $12, $10
    paddw $10, $12, $10
    paddw $5, $12, $3
    psubw $3, $12, $3
    pabsh $12, $25
    phmadh $13, $16, $13
    paddsh $8, $8, $12
    lq $12, 16($4)
    phmadh $25, $16, $1
    lq $1, 48($4)
    pmulth $0, $9, $12
    lq $9, 288($24)
    paddw $12, $14, $13
    lq $4, 80($24)
    lq $16, 304($24)
    psubw $17, $14, $25
    paddw $25, $14, $25
    pmfhl.sh $18
    pmulth $0, $11, $1
    psubw $11, $14, $13
    lq $13, 320($24)
    pabsh $14, $18
    paddsh $8, $8, $14
    pmfhl.sh $14
    pextuh $1, $14, $18
    pextlh $18, $14, $18
    phmadh $9, $18, $9
    pabsh $14, $14
    lq $19, 336($24)
    phmadh $16, $18, $16
    paddsh $8, $8, $14
    psubw $14, $5, $9
    psraw $14, $14, 11
    paddw $9, $5, $9
    psraw $9, $9, 11
    phmadh $13, $18, $13
    paddw $5, $10, $16
    psraw $5, $5, 11
    phmadh $18, $18, $19
    psubw $19, $15, $13
    psubw $10, $10, $16
    psraw $16, $19, 11
    psraw $10, $10, 11
    paddw $13, $15, $13
    psraw $13, $13, 11
    pcgth $2, $8, $4
    lq $8, 288($24)
    psubw $15, $3, $18
    lq $4, 304($24)
    paddw $3, $3, $18
    lq $18, 320($24)
    phmadh $8, $1, $8
    psraw $3, $3, 11
    phmadh $4, $1, $4
    psraw $15, $15, 11
    lq $19, 336($24)
    paddw $20, $12, $8
    psraw $20, $20, 11
    phmadh $18, $1, $18
    paddw $21, $25, $4
    psubw $8, $12, $8
    psraw $8, $8, 11
    pinteh $9, $20, $9
    psubw $12, $25, $4
    phmadh $25, $1, $19
    pinteh $8, $8, $14
    psubw $14, $17, $18
    psraw $12, $12, 11
    pinteh $10, $12, $10
    psraw $12, $21, 11
    pinteh $12, $12, $5
    paddw $1, $17, $18
    lq $4, 16($24)
    psraw $1, $1, 11
    lq $5, 224($24)
    pinteh $13, $1, $13
    lq $1, 32($24)
    psubw $17, $11, $25
    paddw $11, $11, $25
    psraw $14, $14, 11
    psraw $25, $17, 11
    pinteh $14, $14, $16
    lq $16, 48($24)
    pextlw $17, $12, $9
    lq $18, 64($24)
    psraw $11, $11, 11
    pinteh $3, $11, $3
    pinteh $11, $25, $15
    lq $15, 96($24)
    pextuw $9, $12, $9
    pextlw $12, $3, $13
    lq $25, 112($24)
    pcpyld $19, $12, $17
    pextuw $3, $3, $13
    phmadh $13, $19, $1
    pcpyld $1, $3, $9
    pcpyud $12, $17, $12
    phmadh $4, $19, $4
    pcpyud $3, $9, $3
    lq $9, 128($24)
    phmadh $16, $1, $16
    lq $17, 144($24)
    paddw $13, $13, $5
    phmadh $1, $1, $18
    paddw $4, $4, $5
    lq $5, 160($24)
    phmadh $15, $12, $15
    paddw $18, $4, $16
    lq $19, 176($24)
    phmadh $25, $3, $25
    paddw $20, $13, $1
    phmadh $9, $12, $9
    psubw $13, $13, $1
    paddw $15, $15, $25
    psubw $25, $4, $16
    lq $1, 192($24)
    psubw $4, $18, $15
    phmadh $5, $12, $5
    paddw $15, $18, $15
    lq $16, 208($24)
    phmadh $17, $3, $17
    psraw $4, $4, 12
    psraw $15, $15, 12
    phmadh $18, $3, $19
    paddw $9, $9, $17
    phmadh $3, $3, $16
    paddw $16, $20, $9
    psraw $16, $16, 12
    psubw $9, $20, $9
    psraw $9, $9, 12
    phmadh $12, $12, $1
    paddw $1, $5, $18
    paddw $5, $13, $1
    psraw $5, $5, 12
    psubw $13, $13, $1
    psraw $13, $13, 12
    paddw $3, $12, $3
    psubw $12, $25, $3
    psraw $12, $12, 12
    pinteh $15, $16, $15
    paddsh $15, $15, $15
    paddw $3, $25, $3
    psraw $3, $3, 12
    paddsh $15, $15, $15
    lq $25, 240($24)
    pinteh $12, $13, $12
    lw $13, 0($6)
    pinteh $3, $3, $5
    paddsh $3, $3, $3
    paddsh $3, $3, $3
    paddsh $12, $12, $12
    paddsh $12, $12, $12
    psrlh $12, $12, 8
    psrlh $3, $3, 8
    pinteh $9, $4, $9
    psrlh $15, $15, 8
    lw $1, 4($6)
    paddsh $9, $9, $9
    paddsh $9, $9, $9
    lw $4, 8($6)
    ppacb $3, $3, $15
    lq $15, 240($24)
    psrlh $9, $9, 8
    lw $5, 12($6)
    ppacb $9, $9, $12
    pinth $3, $3, $3
    pinth $9, $9, $9
    pextlw $12, $9, $3
    pextuw $3, $9, $3
    pxor $9, $12, $25
    pextuw $12, $8, $10
    pextlw $8, $8, $10
    pextlw $10, $14, $11
    pextuw $11, $14, $11
    pcpyld $14, $8, $10
    pcpyud $25, $9, $9
    lq $16, 16($24)
    pcpyud $17, $11, $12
    lq $18, 224($24)
    pcpyud $8, $10, $8
    lq $10, 32($24)
    pcpyld $11, $12, $11
    phmadh $12, $14, $16
    addu $1, $1, $7
    addu $13, $13, $7
    sdl $9, 7($13)
    pxor $3, $3, $15
    lq $15, 48($24)
    addu $4, $4, $7
    lq $16, 64($24)
    paddw $12, $12, $18
    sdr $9, 0($13)
    phmadh $9, $14, $10
    sdr $25, 0($1)
    pcpyud $10, $3, $3
    lq $13, 112($24)
    phmadh $14, $11, $15
    lq $15, 96($24)
    addu $5, $5, $7
    lq $19, 144($24)
    phmadh $11, $11, $16
    lq $16, 128($24)
    paddw $9, $9, $18
    lq $18, 160($24)
    phmadh $15, $8, $15
    paddw $20, $12, $14
    sdl $3, 7($4)
    lq $21, 176($24)
    phmadh $13, $17, $13
    sdl $25, 7($1)
    paddw $25, $9, $11
    sdl $10, 7($5)
    phmadh $1, $8, $16
    psubw $12, $12, $14
    sdr $3, 0($4)
    psubw $3, $9, $11
    sdr $10, 0($5)
    lq $9, 192($24)
    phmadh $10, $17, $19
    paddw $11, $15, $13
    paddw $13, $20, $11
    lq $14, 208($24)
    phmadh $15, $17, $21
    psraw $13, $13, 12
    paddw $10, $1, $10
    paddw $1, $25, $10
    psubw $11, $20, $11
    psraw $11, $11, 12
    phmadh $4, $8, $18
    psubw $10, $25, $10
    psraw $10, $10, 12
    phmadh $14, $17, $14
    psraw $25, $1, 12
    phmadh $8, $8, $9
    paddw $9, $4, $15
    paddw $15, $3, $9
    psubw $3, $3, $9
    psraw $9, $15, 12
    paddw $8, $8, $14
    psubw $14, $12, $8
    paddw $8, $12, $8
    psraw $3, $3, 12
    pinteh $12, $25, $13
    paddsh $12, $12, $12
    psraw $13, $14, 12
    psraw $8, $8, 12
    paddsh $12, $12, $12
    lw $14, 16($6)
    pinteh $3, $3, $13
    lq $13, 240($24)
    pinteh $8, $8, $9
    paddsh $8, $8, $8
    psrlh $9, $12, 8
    paddsh $3, $3, $3
    lw $12, 20($6)
    paddsh $3, $3, $3
    paddsh $8, $8, $8
    psrlh $3, $3, 8
    pinteh $10, $11, $10
    psrlh $8, $8, 8
    lq $11, 240($24)
    paddsh $10, $10, $10
    paddsh $10, $10, $10
    lw $15, 24($6)
    psrlh $10, $10, 8
    ppacb $3, $10, $3
    ppacb $8, $8, $9
    ld $16, 0($29)
    pinth $8, $8, $8
    lw $9, 28($6)
    pinth $3, $3, $3
    ld $19, 24($29)
    pextuw $10, $3, $8
    ld $21, 40($29)
    pextlw $3, $3, $8
    ld $20, 32($29)
    pxor $3, $3, $13
    ld $18, 16($29)
    addu $8, $14, $7
    ld $17, 8($29)
    sdr $3, 0($8)
    pcpyud $13, $3, $3
    addu $12, $12, $7
    sdl $3, 7($8)
    sdl $13, 7($12)
    pxor $3, $10, $11
    sdr $13, 0($12)
    addu $8, $15, $7
    sdr $3, 0($8)
    pcpyud $10, $3, $3
    sdl $3, 7($8)
    addu $3, $9, $7
    sdr $10, 0($3)
    sdl $10, 7($3)
    pcpyud $3, $2, $2
    addiu $29, $29, 80
    jr $31
    or $2, $2, $3
    .p2align 3
5:
    sd $16, 0($29)
    sd $17, 8($29)
    lq $3, 64($4)
    pabsh $25, $8
    lq $1, 32($4)
    lq $5, 96($4)
    pmulth $0, $12, $3
    lq $3, 16($24)
    lq $12, 32($24)
    lq $16, 0($24)
    pmfhl.sh $17
    sd $18, 16($29)
    pmulth $0, $10, $1
    lq $10, 48($24)
    pextlh $1, $17, $8
    sd $19, 24($29)
    pextuh $8, $17, $8
    sd $20, 32($29)
    pabsh $17, $17
    sd $21, 40($29)
    pmfhl.sh $18
    sd $22, 48($29)
    pmulth $0, $14, $5
    paddsh $14, $25, $17
    lq $25, 64($24)
    pabsh $5, $18
    paddsh $14, $14, $5
    lq $5, 16($24)
    pmfhl.sh $17
    pextlh $19, $17, $18
    lq $20, 0($24)
    pextuh $18, $17, $18
    phmadh $3, $1, $3
    pabsh $17, $17
    phmadh $12, $1, $12
    paddsh $14, $14, $17
    lq $1, 32($24)
    phmadh $10, $19, $10
    lq $17, 48($24)
    paddw $3, $3, $16
    lq $21, 64($24)
    phmadh $25, $19, $25
    paddw $12, $12, $16
    lq $16, 16($4)
    phmadh $5, $8, $5
    paddw $19, $3, $10
    lq $22, 80($4)
    pmulth $0, $9, $16
    psubw $3, $3, $10
    paddw $9, $12, $25
    psubw $10, $12, $25
    lq $12, 48($4)
    paddw $25, $5, $20
    pmfhl.sh $5
    phmadh $8, $8, $1
    pabsh $1, $5
    phmadh $16, $18, $17
    paddsh $14, $14, $1
    phmadh $1, $18, $21
    paddw $8, $8, $20
    lq $4, 112($4)
    pmulth $0, $13, $22
    paddw $13, $25, $16
    psubw $17, $8, $1
    psubw $25, $25, $16
    paddw $8, $8, $1
    lq $1, 96($24)
    pmfhl.sh $16
    lq $18, 112($24)
    pmulth $0, $11, $12
    pextlh $11, $16, $5
    lq $12, 80($24)
    pextuh $5, $16, $5
    pabsh $16, $16
    pmfhl.sh $20
    pmulth $0, $15, $4
    paddsh $14, $14, $16
    lq $15, 128($24)
    pabsh $4, $20
    lq $16, 144($24)
    paddsh $14, $14, $4
    pmfhl.sh $4
    pextuh $21, $4, $20
    pextlh $20, $4, $20
    phmadh $1, $11, $1
    pabsh $4, $4
    phmadh $18, $20, $18
    paddsh $14, $14, $4
    lq $4, 160($24)
    phmadh $15, $11, $15
    lq $22, 176($24)
    pcgth $2, $14, $12
    lq $12, 192($24)
    paddw $14, $1, $18
    paddw $1, $19, $14
    lq $18, 208($24)
    psubw $14, $19, $14
    phmadh $16, $20, $16
    psraw $1, $1, 11
    phmadh $4, $11, $4
    psraw $14, $14, 11
    lq $19, 96($24)
    paddw $15, $15, $16
    phmadh $16, $20, $22
    psubw $22, $9, $15
    paddw $9, $9, $15
    lq $15, 112($24)
    phmadh $11, $11, $12
    psraw $12, $22, 11
    psraw $9, $9, 11
    paddw $4, $4, $16
    phmadh $16, $20, $18
    paddw $18, $10, $4
    lq $20, 128($24)
    psubw $10, $10, $4
    psraw $4, $18, 11
    lq $18, 144($24)
    psraw $10, $10, 11
    paddw $11, $11, $16
    phmadh $15, $21, $15
    psubw $16, $3, $11
    phmadh $19, $5, $19
    paddw $3, $3, $11
    psraw $11, $16, 11
    psraw $3, $3, 11
    lq $16, 160($24)
    paddw $15, $19, $15
    lq $19, 176($24)
    phmadh $20, $5, $20
    paddw $22, $13, $15
    psubw $13, $13, $15
    phmadh $15, $21, $18
    psraw $18, $22, 11
    psraw $13, $13, 11
    pinteh $1, $18, $1
    lq $18, 192($24)
    paddw $15, $20, $15
    pinteh $13, $13, $14
    lq $14, 208($24)
    phmadh $16, $5, $16
    paddw $20, $8, $15
    phmadh $19, $21, $19
    psubw $8, $8, $15
    psraw $15, $20, 11
    pinteh $9, $15, $9
    psraw $8, $8, 11
    paddw $15, $16, $19
    pinteh $8, $8, $12
    phmadh $12, $5, $18
    paddw $5, $17, $15
    psubw $15, $17, $15
    phmadh $14, $21, $14
    psraw $5, $5, 11
    pinteh $4, $5, $4
    lq $5, 16($24)
    psraw $15, $15, 11
    lq $16, 224($24)
    paddw $12, $12, $14
    pinteh $10, $15, $10
    lq $14, 32($24)
    paddw $15, $25, $12
    psubw $12, $25, $12
    lq $25, 48($24)
    lq $17, 64($24)
    psraw $15, $15, 11
    pinteh $3, $15, $3
    psraw $12, $12, 11
    pinteh $11, $12, $11
    pextlw $12, $9, $1
    lq $15, 96($24)
    pextlw $18, $3, $4
    pextuw $9, $9, $1
    pextuw $3, $3, $4
    lq $1, 112($24)
    pcpyld $4, $18, $12
    pcpyud $12, $12, $18
    pcpyld $18, $3, $9
    pcpyud $3, $9, $3
    lq $9, 128($24)
    phmadh $5, $4, $5
    lq $19, 144($24)
    pextlw $20, $10, $11
    phmadh $14, $4, $14
    pextlw $4, $13, $8
    paddw $5, $5, $16
    phmadh $25, $18, $25
    paddw $14, $14, $16
    lq $16, 160($24)
    phmadh $17, $18, $17
    pextuw $10, $10, $11
    phmadh $11, $12, $15
    paddw $15, $5, $25
    lq $18, 176($24)
    phmadh $1, $3, $1
    paddw $21, $14, $17
    psubw $14, $14, $17
    psubw $25, $5, $25
    lq $5, 192($24)
    paddw $11, $11, $1
    phmadh $9, $12, $9
    paddw $1, $15, $11
    lq $17, 208($24)
    phmadh $19, $3, $19
    psubw $11, $15, $11
    psraw $15, $1, 12
    psraw $11, $11, 12
    paddw $9, $9, $19
    phmadh $1, $3, $18
    paddw $18, $21, $9
    phmadh $16, $12, $16
    psubw $9, $21, $9
    psraw $9, $9, 12
    psraw $18, $18, 12
    phmadh $12, $12, $5
    paddw $1, $16, $1
    phmadh $3, $3, $17
    paddw $5, $14, $1
    psubw $14, $14, $1
    psraw $1, $5, 12
    psraw $14, $14, 12
    paddw $3, $12, $3
    psubw $12, $25, $3
    paddw $3, $25, $3
    psraw $3, $3, 12
    psraw $12, $12, 12
    lq $25, 240($24)
    pinteh $15, $18, $15
    paddsh $15, $15, $15
    lw $5, 0($6)
    pinteh $3, $3, $1
    paddsh $15, $15, $15
    paddsh $3, $3, $3
    psrlh $15, $15, 8
    pinteh $12, $14, $12
    lw $14, 4($6)
    paddsh $3, $3, $3
    paddsh $12, $12, $12
    pinteh $9, $11, $9
    psrlh $3, $3, 8
    paddsh $11, $12, $12
    lq $12, 240($24)
    paddsh $9, $9, $9
    psrlh $11, $11, 8
    paddsh $9, $9, $9
    lw $1, 8($6)
    psrlh $9, $9, 8
    ppacb $3, $3, $15
    ppacb $9, $9, $11
    lw $11, 12($6)
    pinth $3, $3, $3
    pinth $9, $9, $9
    pextuw $15, $9, $3
    pextlw $3, $9, $3
    pxor $3, $3, $25
    pextuw $8, $13, $8
    pcpyld $9, $4, $20
    pcpyud $13, $20, $4
    pcpyld $25, $8, $10
    addu $4, $5, $7
    sdl $3, 7($4)
    pcpyud $8, $10, $8
    pcpyud $10, $3, $3
    sdr $3, 0($4)
    lq $3, 16($24)
    addu $14, $14, $7
    lq $4, 32($24)
    pxor $12, $15, $12
    lq $15, 48($24)
    phmadh $3, $9, $3
    lq $5, 224($24)
    addu $1, $1, $7
    lq $16, 64($24)
    phmadh $9, $9, $4
    sdr $10, 0($14)
    pcpyud $4, $12, $12
    lq $17, 96($24)
    paddw $3, $3, $5
    lq $18, 112($24)
    phmadh $16, $25, $16
    lq $19, 128($24)
    paddw $9, $9, $5
    lq $5, 144($24)
    phmadh $15, $25, $15
    sdl $10, 7($14)
    addu $10, $11, $7
    lq $11, 160($24)
    phmadh $14, $13, $17
    sdl $12, 7($1)
    paddw $25, $9, $16
    sdr $12, 0($1)
    paddw $12, $3, $15
    lq $1, 176($24)
    phmadh $17, $8, $18
    sdl $4, 7($10)
    psubw $9, $9, $16
    sdr $4, 0($10)
    psubw $3, $3, $15
    lq $10, 192($24)
    phmadh $15, $13, $19
    paddw $14, $14, $17
    phmadh $4, $8, $5
    paddw $5, $12, $14
    lq $16, 208($24)
    psubw $12, $12, $14
    psraw $14, $5, 12
    phmadh $11, $13, $11
    psraw $12, $12, 12
    paddw $15, $15, $4
    phmadh $1, $8, $1
    paddw $4, $25, $15
    psubw $15, $25, $15
    psraw $25, $4, 12
    psraw $15, $15, 12
    phmadh $10, $13, $10
    paddw $11, $11, $1
    phmadh $8, $8, $16
    paddw $13, $9, $11
    psubw $9, $9, $11
    psraw $11, $13, 12
    psraw $9, $9, 12
    paddw $8, $10, $8
    paddw $10, $3, $8
    psubw $3, $3, $8
    psraw $8, $10, 12
    psraw $3, $3, 12
    lq $10, 240($24)
    pinteh $13, $25, $14
    paddsh $13, $13, $13
    lw $14, 16($6)
    paddsh $13, $13, $13
    pinteh $8, $8, $11
    psrlh $11, $13, 8
    pinteh $3, $9, $3
    paddsh $8, $8, $8
    paddsh $8, $8, $8
    lw $9, 20($6)
    paddsh $3, $3, $3
    pinteh $12, $12, $15
    psrlh $8, $8, 8
    paddsh $3, $3, $3
    lq $13, 240($24)
    psrlh $3, $3, 8
    paddsh $12, $12, $12
    lw $15, 24($6)
    paddsh $12, $12, $12
    psrlh $12, $12, 8
    ppacb $8, $8, $11
    ld $22, 48($29)
    ppacb $3, $12, $3
    lw $11, 28($6)
    pinth $8, $8, $8
    ld $21, 40($29)
    pinth $3, $3, $3
    ld $20, 32($29)
    pextlw $12, $3, $8
    ld $18, 16($29)
    pextuw $3, $3, $8
    ld $19, 24($29)
    pxor $8, $12, $10
    ld $17, 8($29)
    addu $10, $14, $7
    ld $16, 0($29)
    sdl $8, 7($10)
    pcpyud $12, $8, $8
    sdr $8, 0($10)
    addu $8, $9, $7
    sdl $12, 7($8)
    pxor $3, $3, $13
    sdr $12, 0($8)
    addu $8, $15, $7
    sdl $3, 7($8)
    pcpyud $9, $3, $3
    sdr $3, 0($8)
    addu $3, $11, $7
    sdl $9, 7($3)
    sdr $9, 0($3)
    pcpyud $3, $2, $2
    addiu $29, $29, 80
    jr $31
    or $2, $2, $3
    .p2align 3
3:  /* DC only: ((dc * q + 4) >> 3) wrapped to 10 bits, + 128, clamped */
    lh $2, 0($4)
    lh $3, 0($5)
    lw $8, 0($6)
    lw $9, 4($6)
    mult $2, $2, $3
    lw $10, 8($6)
    lw $11, 12($6)
    lw $12, 16($6)
    lw $13, 20($6)
    addiu $2, $2, 4
    lw $14, 24($6)
    sll $2, $2, 19
    lw $15, 28($6)
    sra $2, $2, 22
    addu $8, $8, $7
    addiu $2, $2, 128
    addu $9, $9, $7
    pmaxh $2, $2, $0
    lq $3, 352($24)
    addu $10, $10, $7
    addu $11, $11, $7
    pminh $2, $2, $3
    pextlb $2, $2, $2
    pcpyh $2, $2
    addu $12, $12, $7
    addu $13, $13, $7
    addu $14, $14, $7
    addu $15, $15, $7
    sdl $2, 7($8)
    sdr $2, 0($8)
    sdl $2, 7($9)
    sdr $2, 0($9)
    sdl $2, 7($10)
    sdr $2, 0($10)
    sdl $2, 7($11)
    sdr $2, 0($11)
    sdl $2, 7($12)
    sdr $2, 0($12)
    sdl $2, 7($13)
    sdr $2, 0($13)
    sdl $2, 7($14)
    sdr $2, 0($14)
    sdl $2, 7($15)
    sdr $2, 0($15)
    addiu $29, $29, 80
    jr $31
    addu $2, $0, $0
    .end jsimd_idct_islow_core_ps2mmi

    .p2align 6
    .globl jsimd_ycc_rgbx_aligned_ps2mmi
    .ent jsimd_ycc_rgbx_aligned_ps2mmi
jsimd_ycc_rgbx_aligned_ps2mmi:
    addiu $29, $29, -48
    sd $16, 0($29)
    sd $17, 8($29)
    sd $18, 16($29)
    sd $19, 24($29)
    sd $20, 32($29)
    .p2align 3
1:
    lq $2, 64($9)
    lq $3, 0($6)
    lq $10, 0($5)
    lq $11, 96($9)
    pxor $3, $3, $2
    lq $12, 80($9)
    pxor $2, $10, $2
    lq $10, 0($9)
    pextlb $11, $3, $11
    lq $13, 32($9)
    pextlb $12, $2, $12
    lq $14, 48($9)
    pextlh $15, $11, $12
    lq $24, 0($4)
    phmadh $25, $15, $10
    lq $1, 112($9)
    pextuh $11, $11, $12
    lq $12, 16($9)
    phmadh $10, $11, $10
    lq $16, 144($9)
    pextlb $1, $1, $24
    phmadh $17, $15, $13
    psraw $25, $25, 22
    psraw $10, $10, 22
    lq $18, 144($9)
    ppach $10, $10, $25
    paddw $25, $17, $14
    lq $17, 144($9)
    psraw $25, $25, 23
    phmadh $13, $11, $13
    lq $19, 80($9)
    paddsh $10, $1, $10
    lq $20, 96($9)
    phmadh $11, $11, $12
    pextub $2, $2, $19
    paddw $13, $13, $14
    psraw $13, $13, 23
    psraw $11, $11, 22
    ppach $13, $13, $25
    lq $14, 0($9)
    phmadh $12, $15, $12
    pextub $3, $3, $20
    pmaxh $10, $10, $16
    paddsh $13, $1, $13
    psraw $12, $12, 22
    ppach $11, $11, $12
    lq $12, 32($9)
    paddsh $11, $1, $11
    lq $15, 48($9)
    pextlh $25, $3, $2
    phmadh $1, $25, $14
    pmaxh $13, $13, $18
    lq $16, 16($9)
    pextuh $2, $3, $2
    phmadh $3, $2, $14
    pmaxh $11, $11, $17
    lq $14, 112($9)
    phmadh $17, $25, $12
    lq $18, 144($9)
    psraw $1, $1, 22
    psraw $3, $3, 22
    lq $19, 144($9)
    ppach $3, $3, $1
    lq $1, 144($9)
    phmadh $12, $2, $12
    paddw $17, $17, $15
    phmadh $2, $2, $16
    psraw $17, $17, 23
    paddw $12, $12, $15
    psraw $12, $12, 23
    lq $15, 128($9)
    ppach $12, $12, $17
    phmadh $25, $25, $16
    psraw $2, $2, 22
    pextub $14, $14, $24
    paddsh $3, $14, $3
    psraw $24, $25, 22
    ppach $2, $2, $24
    pmaxh $3, $3, $18
    paddsh $12, $14, $12
    paddsh $2, $14, $2
    pmaxh $2, $2, $1
    pmaxh $12, $12, $19
    ppacb $12, $12, $13
    ppacb $2, $2, $11
    pextub $11, $15, $2
    ppacb $3, $3, $10
    pextlb $10, $12, $3
    pextub $3, $12, $3
    pextlh $12, $11, $3
    pextlb $2, $15, $2
    pextlh $13, $2, $10
    pextuh $2, $2, $10
    pextuh $3, $11, $3
    sq $12, 32($7)
    addiu $5, $5, 16
    sq $2, 16($7)
    addiu $6, $6, 16
    sq $3, 48($7)
    addiu $4, $4, 16
    sq $13, 0($7)
    addiu $8, $8, -1
    bnez $8, 1b
    addiu $7, $7, 64
    ld $16, 0($29)
    ld $17, 8($29)
    ld $18, 16($29)
    ld $19, 24($29)
    ld $20, 32($29)
    jr $31
    addiu $29, $29, 48
    .end jsimd_ycc_rgbx_aligned_ps2mmi

    .p2align 6
    .globl jsimd_merged_h2v1_rgbx_aligned_ps2mmi
    .ent jsimd_merged_h2v1_rgbx_aligned_ps2mmi
jsimd_merged_h2v1_rgbx_aligned_ps2mmi:
    .p2align 3
1:
    ld $2, 0($6)
    lq $3, 64($11)
    ld $12, 0($7)
    pxor $2, $2, $3
    lq $13, 80($11)
    pxor $3, $12, $3
    lq $12, 96($11)
    pextlb $2, $2, $13
    lq $13, 0($11)
    pextlb $3, $3, $12
    pextlh $12, $3, $2
    phmadh $14, $12, $13
    pextuh $2, $3, $2
    phmadh $3, $2, $13
    lq $13, 32($11)
    psraw $14, $14, 22
    phmadh $15, $12, $13
    psraw $3, $3, 22
    phmadh $13, $2, $13
    ppach $3, $3, $14
    lq $14, 48($11)
    pmaxh $24, $3, $0
    psubh $3, $24, $3
    paddw $15, $15, $14
    paddw $13, $13, $14
    lq $14, 16($11)
    psraw $15, $15, 23
    psraw $13, $13, 23
    ppach $13, $13, $15
    phmadh $12, $12, $14
    ppacb $3, $3, $24
    phmadh $2, $2, $14
    pextlb $14, $3, $3
    psraw $12, $12, 22
    pmaxh $15, $13, $0
    psraw $2, $2, 22
    ppach $2, $2, $12
    psubh $12, $15, $13
    pextub $3, $3, $3
    ppacb $12, $12, $15
    pextlb $13, $12, $12
    pextub $12, $12, $12
    pmaxh $15, $2, $0
    psubh $2, $15, $2
    lq $24, 0($4)
    ppacb $2, $2, $15
    pextlb $15, $2, $2
    pextub $2, $2, $2
    paddub $15, $24, $15
    paddub $13, $24, $13
    psubub $12, $13, $12
    paddub $13, $24, $14
    psubub $3, $13, $3
    lq $13, 128($11)
    pextlb $14, $12, $3
    psubub $2, $15, $2
    pextlb $15, $13, $2
    pextlh $24, $15, $14
    pextub $3, $12, $3
    pextuh $12, $15, $14
    pextub $2, $13, $2
    pextlh $13, $2, $3
    pextuh $2, $2, $3
    sq $24, 0($8)
    addiu $7, $7, 8
    sq $12, 16($8)
    addiu $4, $4, 16
    sq $13, 32($8)
    addiu $10, $10, -1
    sq $2, 48($8)
    addiu $6, $6, 8
    bnez $10, 1b
    addiu $8, $8, 64
    jr $31
    nop
    .end jsimd_merged_h2v1_rgbx_aligned_ps2mmi

    .p2align 6
    .globl jsimd_merged_h2v2_rgbx_aligned_ps2mmi
    .ent jsimd_merged_h2v2_rgbx_aligned_ps2mmi
jsimd_merged_h2v2_rgbx_aligned_ps2mmi:
    addiu $29, $29, -32
    sd $16, 0($29)
    sd $17, 8($29)
    sd $18, 16($29)
    sd $19, 24($29)
    .p2align 3
1:
    lq $2, 64($11)
    ld $3, 0($6)
    ld $12, 0($7)
    lq $13, 96($11)
    pxor $3, $3, $2
    lq $14, 80($11)
    pxor $2, $12, $2
    lq $12, 0($11)
    pextlb $2, $2, $13
    pextlb $3, $3, $14
    pextlh $13, $2, $3
    lq $14, 32($11)
    phmadh $15, $13, $12
    pextuh $2, $2, $3
    phmadh $3, $2, $12
    lq $12, 48($11)
    psraw $15, $15, 22
    phmadh $24, $13, $14
    psraw $3, $3, 22
    ppach $3, $3, $15
    lq $15, 16($11)
    phmadh $14, $2, $14
    paddw $24, $24, $12
    psraw $24, $24, 23
    phmadh $13, $13, $15
    paddw $12, $14, $12
    psraw $12, $12, 23
    ppach $12, $12, $24
    phmadh $2, $2, $15
    psraw $13, $13, 22
    pmaxh $14, $12, $0
    pmaxh $15, $3, $0
    psraw $2, $2, 22
    ppach $2, $2, $13
    psubh $3, $15, $3
    ppacb $3, $3, $15
    pextlb $13, $3, $3
    pextub $3, $3, $3
    psubh $12, $14, $12
    ppacb $12, $12, $14
    lq $14, 0($4)
    pextub $15, $12, $12
    pextlb $12, $12, $12
    pmaxh $24, $2, $0
    psubh $2, $24, $2
    paddub $25, $14, $13
    ppacb $2, $2, $24
    pextlb $24, $2, $2
    pextub $2, $2, $2
    lq $1, 128($11)
    paddub $16, $14, $24
    psubub $25, $25, $3
    paddub $14, $14, $12
    psubub $14, $14, $15
    psubub $16, $16, $2
    pextlb $17, $14, $25
    pextub $18, $1, $16
    pextlb $1, $1, $16
    pextub $14, $14, $25
    lq $25, 0($5)
    pextuh $16, $1, $17
    pextuh $19, $18, $14
    pextlh $1, $1, $17
    pextlh $14, $18, $14
    sq $1, 0($8)
    paddub $13, $25, $13
    sq $14, 32($8)
    paddub $14, $25, $24
    sq $16, 16($8)
    psubub $3, $13, $3
    sq $19, 48($8)
    paddub $12, $25, $12
    lq $13, 128($11)
    psubub $12, $12, $15
    psubub $2, $14, $2
    pextlb $14, $12, $3
    pextub $3, $12, $3
    pextlb $12, $13, $2
    pextlh $15, $12, $14
    pextuh $12, $12, $14
    pextub $2, $13, $2
    pextlh $13, $2, $3
    pextuh $2, $2, $3
    sq $15, 0($9)
    addiu $10, $10, -1
    sq $13, 32($9)
    addiu $6, $6, 8
    sq $12, 16($9)
    addiu $5, $5, 16
    sq $2, 48($9)
    addiu $7, $7, 8
    addiu $9, $9, 64
    addiu $4, $4, 16
    bnez $10, 1b
    addiu $8, $8, 64
    ld $16, 0($29)
    ld $17, 8($29)
    ld $18, 16($29)
    ld $19, 24($29)
    jr $31
    addiu $29, $29, 32
    .end jsimd_merged_h2v2_rgbx_aligned_ps2mmi

    .p2align 6
    .globl jsimd_ycc_rgbx_unaligned_ps2mmi
    .ent jsimd_ycc_rgbx_unaligned_ps2mmi
jsimd_ycc_rgbx_unaligned_ps2mmi:
    addiu $29, $29, -32
    sd $16, 0($29)
    sd $17, 8($29)
    sd $18, 16($29)
    sd $19, 24($29)
    .p2align 3
1:
    ldl $2, 7($5)
    ldl $3, 15($5)
    ldr $3, 8($5)
    ldl $10, 7($6)
    ldr $10, 0($6)
    ldr $2, 0($5)
    ldl $11, 15($6)
    ldr $11, 8($6)
    pcpyld $2, $3, $2
    lq $3, 64($9)
    ldl $12, 7($4)
    pcpyld $10, $11, $10
    ldl $11, 15($4)
    pxor $2, $2, $3
    ldr $12, 0($4)
    pxor $3, $10, $3
    lq $10, 80($9)
    ldr $11, 8($4)
    lq $13, 96($9)
    pextlb $10, $2, $10
    lq $14, 0($9)
    pcpyld $11, $11, $12
    lq $12, 32($9)
    pextlb $13, $3, $13
    lq $15, 16($9)
    pextlh $24, $13, $10
    lq $25, 48($9)
    phmadh $1, $24, $14
    pextuh $10, $13, $10
    lq $13, 112($9)
    phmadh $16, $10, $12
    lq $17, 144($9)
    pextlb $13, $13, $11
    phmadh $14, $10, $14
    psraw $1, $1, 22
    phmadh $12, $24, $12
    lq $18, 144($9)
    paddw $16, $16, $25
    psraw $14, $14, 22
    ppach $14, $14, $1
    lq $1, 80($9)
    phmadh $24, $24, $15
    lq $19, 144($9)
    paddw $12, $12, $25
    lq $25, 96($9)
    phmadh $10, $10, $15
    psraw $12, $12, 23
    psraw $15, $24, 22
    pextub $2, $2, $1
    psraw $10, $10, 22
    ppach $10, $10, $15
    psraw $15, $16, 23
    ppach $12, $15, $12
    lq $15, 0($9)
    pextub $3, $3, $25
    lq $24, 32($9)
    pextuh $25, $3, $2
    pextlh $2, $3, $2
    paddsh $3, $13, $12
    pmaxh $3, $3, $18
    paddsh $12, $13, $14
    lq $14, 48($9)
    phmadh $1, $2, $24
    pmaxh $12, $12, $17
    phmadh $24, $25, $24
    paddsh $10, $13, $10
    lq $13, 16($9)
    phmadh $16, $25, $15
    pmaxh $10, $10, $19
    lq $17, 112($9)
    phmadh $15, $2, $15
    lq $18, 144($9)
    paddw $24, $24, $14
    psraw $16, $16, 22
    phmadh $2, $2, $13
    psraw $24, $24, 23
    phmadh $13, $25, $13
    psraw $15, $15, 22
    lq $25, 144($9)
    ppach $15, $16, $15
    lq $16, 144($9)
    paddw $14, $1, $14
    psraw $14, $14, 23
    ppach $14, $24, $14
    lq $24, 128($9)
    psraw $2, $2, 22
    psraw $13, $13, 22
    pextub $11, $17, $11
    ppach $2, $13, $2
    paddsh $13, $11, $15
    paddsh $14, $11, $14
    pmaxh $14, $14, $25
    paddsh $2, $11, $2
    pmaxh $11, $13, $18
    pmaxh $2, $2, $16
    ppacb $11, $11, $12
    ppacb $3, $14, $3
    pextlb $12, $3, $11
    ppacb $2, $2, $10
    pextlb $10, $24, $2
    pextub $2, $24, $2
    pextuh $13, $10, $12
    pextub $3, $3, $11
    pextuh $11, $2, $3
    pextlh $2, $2, $3
    pextlh $3, $10, $12
    pcpyud $10, $3, $3
    sdl $3, 7($7)
    sdr $10, 8($7)
    pcpyud $12, $13, $13
    sdr $3, 0($7)
    pcpyud $3, $2, $2
    sdl $13, 23($7)
    pcpyud $14, $11, $11
    sdl $12, 31($7)
    addiu $4, $4, 16
    sdl $10, 15($7)
    addiu $6, $6, 16
    sdr $12, 24($7)
    addiu $8, $8, -1
    sdr $3, 40($7)
    addiu $5, $5, 16
    sdr $13, 16($7)
    sdr $11, 48($7)
    sdr $2, 32($7)
    sdl $2, 39($7)
    sdl $11, 55($7)
    sdl $3, 47($7)
    sdl $14, 63($7)
    sdr $14, 56($7)
    bnez $8, 1b
    addiu $7, $7, 64
    ld $16, 0($29)
    ld $17, 8($29)
    ld $18, 16($29)
    ld $19, 24($29)
    jr $31
    addiu $29, $29, 32
    .end jsimd_ycc_rgbx_unaligned_ps2mmi

    .p2align 6
    .globl jsimd_merged_h2v1_rgbx_unaligned_ps2mmi
    .ent jsimd_merged_h2v1_rgbx_unaligned_ps2mmi
jsimd_merged_h2v1_rgbx_unaligned_ps2mmi:
    .p2align 3
1:
    ldl $2, 7($7)
    lq $3, 64($11)
    ldr $2, 0($7)
    ldl $12, 7($6)
    ldr $12, 0($6)
    pxor $2, $2, $3
    lq $13, 96($11)
    lq $14, 80($11)
    pxor $3, $12, $3
    lq $12, 32($11)
    pextlb $2, $2, $13
    lq $13, 0($11)
    pextlb $3, $3, $14
    pextlh $14, $2, $3
    lq $15, 48($11)
    phmadh $24, $14, $13
    pextuh $2, $2, $3
    lq $3, 16($11)
    phmadh $13, $2, $13
    phmadh $25, $2, $12
    psraw $24, $24, 22
    phmadh $12, $14, $12
    psraw $13, $13, 22
    ppach $13, $13, $24
    paddw $24, $25, $15
    phmadh $2, $2, $3
    paddw $12, $12, $15
    phmadh $3, $14, $3
    psraw $14, $24, 23
    psraw $12, $12, 23
    ppach $12, $14, $12
    psraw $3, $3, 22
    pmaxh $14, $13, $0
    psraw $2, $2, 22
    ppach $2, $2, $3
    psubh $3, $14, $13
    ldl $13, 7($4)
    ppacb $3, $3, $14
    pextub $14, $3, $3
    pmaxh $15, $12, $0
    pextlb $3, $3, $3
    ldl $24, 15($4)
    psubh $12, $15, $12
    ppacb $12, $12, $15
    ldr $24, 8($4)
    pextlb $15, $12, $12
    ldr $13, 0($4)
    pmaxh $25, $2, $0
    psubh $2, $25, $2
    ppacb $2, $2, $25
    pextub $12, $12, $12
    pextub $25, $2, $2
    pextlb $2, $2, $2
    lq $1, 128($11)
    pcpyld $13, $24, $13
    paddub $3, $13, $3
    paddub $2, $13, $2
    psubub $2, $2, $25
    paddub $13, $13, $15
    psubub $3, $3, $14
    psubub $12, $13, $12
    pextub $13, $1, $2
    pextlb $14, $12, $3
    pextub $3, $12, $3
    pextlb $2, $1, $2
    pextlh $12, $2, $14
    pextuh $2, $2, $14
    pextlh $14, $13, $3
    pextuh $3, $13, $3
    sdr $12, 0($8)
    pcpyud $13, $12, $12
    sdr $2, 16($8)
    pcpyud $15, $2, $2
    sdl $2, 23($8)
    pcpyud $2, $14, $14
    sdl $12, 7($8)
    pcpyud $12, $3, $3
    sdl $13, 15($8)
    addiu $4, $4, 16
    sdl $14, 39($8)
    addiu $10, $10, -1
    sdr $13, 8($8)
    addiu $7, $7, 8
    sdl $2, 47($8)
    addiu $6, $6, 8
    sdr $14, 32($8)
    sdl $15, 31($8)
    sdr $15, 24($8)
    sdl $3, 55($8)
    sdr $3, 48($8)
    sdr $12, 56($8)
    sdr $2, 40($8)
    sdl $12, 63($8)
    bnez $10, 1b
    addiu $8, $8, 64
    jr $31
    nop
    .end jsimd_merged_h2v1_rgbx_unaligned_ps2mmi

    .p2align 6
    .globl jsimd_merged_h2v2_rgbx_unaligned_ps2mmi
    .ent jsimd_merged_h2v2_rgbx_unaligned_ps2mmi
jsimd_merged_h2v2_rgbx_unaligned_ps2mmi:
    addiu $29, $29, -48
    sd $16, 0($29)
    sd $17, 8($29)
    sd $18, 16($29)
    sd $19, 24($29)
    sd $20, 32($29)
    sd $21, 40($29)
    .p2align 3
1:
    ldl $2, 7($6)
    lq $3, 64($11)
    ldr $2, 0($6)
    ldl $12, 7($7)
    lq $13, 80($11)
    pxor $2, $2, $3
    ldr $12, 0($7)
    lq $14, 96($11)
    pextlb $2, $2, $13
    lq $13, 0($11)
    pxor $3, $12, $3
    lq $12, 32($11)
    pextlb $3, $3, $14
    lq $14, 16($11)
    pextlh $15, $3, $2
    lq $24, 48($11)
    phmadh $25, $15, $13
    pextuh $2, $3, $2
    phmadh $3, $2, $13
    psraw $13, $25, 22
    phmadh $25, $15, $12
    psraw $3, $3, 22
    phmadh $12, $2, $12
    ppach $3, $3, $13
    paddw $13, $25, $24
    psraw $13, $13, 23
    paddw $12, $12, $24
    psraw $12, $12, 23
    ldl $24, 7($4)
    ppach $12, $12, $13
    phmadh $13, $15, $14
    ldr $24, 0($4)
    ldl $15, 15($4)
    pmaxh $25, $3, $0
    phmadh $2, $2, $14
    ldr $15, 8($4)
    psubh $3, $25, $3
    psraw $13, $13, 22
    pmaxh $14, $12, $0
    psraw $2, $2, 22
    ppach $2, $2, $13
    psubh $12, $14, $12
    ppacb $3, $3, $25
    pextlb $13, $3, $3
    ppacb $12, $12, $14
    pextlb $14, $12, $12
    pextub $3, $3, $3
    lq $25, 128($11)
    pextub $12, $12, $12
    pmaxh $1, $2, $0
    psubh $2, $1, $2
    ppacb $2, $2, $1
    pextub $1, $2, $2
    pextlb $2, $2, $2
    pcpyld $15, $15, $24
    paddub $24, $15, $14
    paddub $16, $15, $13
    psubub $24, $24, $12
    psubub $16, $16, $3
    paddub $15, $15, $2
    psubub $15, $15, $1
    pextub $17, $25, $15
    pextub $18, $24, $16
    pextlb $24, $24, $16
    pextlh $16, $17, $18
    pextlb $15, $25, $15
    pextlh $25, $15, $24
    ldl $19, 7($5)
    pextuh $15, $15, $24
    ldl $24, 15($5)
    pextuh $17, $17, $18
    ldr $24, 8($5)
    pcpyud $18, $25, $25
    ldr $19, 0($5)
    pcpyud $20, $15, $15
    sdl $25, 7($8)
    pcpyud $21, $16, $16
    sdr $25, 0($8)
    pcpyud $25, $17, $17
    sdr $15, 16($8)
    pcpyld $24, $24, $19
    sdl $18, 15($8)
    paddub $13, $24, $13
    sdl $15, 23($8)
    paddub $14, $24, $14
    sdr $18, 8($8)
    psubub $3, $13, $3
    sdl $20, 31($8)
    paddub $2, $24, $2
    sdl $16, 39($8)
    psubub $2, $2, $1
    sdr $16, 32($8)
    psubub $12, $14, $12
    lq $13, 128($11)
    pextub $14, $12, $3
    sdr $20, 24($8)
    pextlb $3, $12, $3
    sdr $21, 40($8)
    pextub $12, $13, $2
    sdl $21, 47($8)
    pextlh $15, $12, $14
    sdr $17, 48($8)
    pextlb $2, $13, $2
    sdr $25, 56($8)
    pextlh $13, $2, $3
    sdl $17, 55($8)
    pextuh $2, $2, $3
    sdl $25, 63($8)
    pextuh $3, $12, $14
    sdl $13, 7($9)
    pcpyud $12, $13, $13
    sdr $13, 0($9)
    pcpyud $13, $2, $2
    sdl $12, 15($9)
    pcpyud $14, $15, $15
    sdr $2, 16($9)
    pcpyud $24, $3, $3
    sdr $12, 8($9)
    addiu $7, $7, 8
    sdl $2, 23($9)
    addiu $6, $6, 8
    sdr $15, 32($9)
    addiu $4, $4, 16
    sdl $13, 31($9)
    addiu $10, $10, -1
    sdr $13, 24($9)
    addiu $8, $8, 64
    sdl $15, 39($9)
    addiu $5, $5, 16
    sdl $14, 47($9)
    sdr $3, 48($9)
    sdl $3, 55($9)
    sdl $24, 63($9)
    sdr $14, 40($9)
    sdr $24, 56($9)
    bnez $10, 1b
    addiu $9, $9, 64
    ld $16, 0($29)
    ld $17, 8($29)
    ld $18, 16($29)
    ld $19, 24($29)
    ld $20, 32($29)
    ld $21, 40($29)
    jr $31
    addiu $29, $29, 48
    .end jsimd_merged_h2v2_rgbx_unaligned_ps2mmi

    .p2align 6
    .globl jsimd_ycc_xrgb_aligned_ps2mmi
    .ent jsimd_ycc_xrgb_aligned_ps2mmi
jsimd_ycc_xrgb_aligned_ps2mmi:
    addiu $29, $29, -48
    sd $16, 0($29)
    sd $17, 8($29)
    sd $18, 16($29)
    sd $19, 24($29)
    sd $20, 32($29)
    .p2align 3
1:
    lq $2, 64($9)
    lq $3, 0($6)
    lq $10, 0($5)
    lq $11, 96($9)
    pxor $3, $3, $2
    lq $12, 80($9)
    pxor $2, $10, $2
    lq $10, 0($9)
    pextlb $11, $3, $11
    lq $13, 32($9)
    pextlb $12, $2, $12
    lq $14, 48($9)
    pextlh $15, $11, $12
    lq $24, 0($4)
    phmadh $25, $15, $10
    lq $1, 112($9)
    pextuh $11, $11, $12
    lq $12, 16($9)
    phmadh $10, $11, $10
    lq $16, 144($9)
    pextlb $1, $1, $24
    phmadh $17, $15, $13
    psraw $25, $25, 22
    psraw $10, $10, 22
    lq $18, 144($9)
    ppach $10, $10, $25
    paddw $25, $17, $14
    lq $17, 144($9)
    psraw $25, $25, 23
    phmadh $13, $11, $13
    lq $19, 80($9)
    paddsh $10, $1, $10
    lq $20, 96($9)
    phmadh $11, $11, $12
    pextub $2, $2, $19
    paddw $13, $13, $14
    psraw $13, $13, 23
    psraw $11, $11, 22
    ppach $13, $13, $25
    lq $14, 0($9)
    phmadh $12, $15, $12
    pextub $3, $3, $20
    pmaxh $10, $10, $16
    paddsh $13, $1, $13
    psraw $12, $12, 22
    ppach $11, $11, $12
    lq $12, 32($9)
    paddsh $11, $1, $11
    lq $15, 48($9)
    pextlh $25, $3, $2
    phmadh $1, $25, $14
    pmaxh $13, $13, $18
    lq $16, 16($9)
    pextuh $2, $3, $2
    phmadh $3, $2, $14
    pmaxh $11, $11, $17
    lq $14, 112($9)
    phmadh $17, $25, $12
    lq $18, 144($9)
    psraw $1, $1, 22
    psraw $3, $3, 22
    lq $19, 144($9)
    ppach $3, $3, $1
    lq $1, 144($9)
    phmadh $12, $2, $12
    paddw $17, $17, $15
    phmadh $2, $2, $16
    psraw $17, $17, 23
    paddw $12, $12, $15
    psraw $12, $12, 23
    lq $15, 128($9)
    ppach $12, $12, $17
    phmadh $25, $25, $16
    psraw $2, $2, 22
    pextub $14, $14, $24
    paddsh $3, $14, $3
    psraw $24, $25, 22
    ppach $2, $2, $24
    pmaxh $3, $3, $18
    paddsh $12, $14, $12
    paddsh $2, $14, $2
    pmaxh $2, $2, $1
    pmaxh $12, $12, $19
    ppacb $12, $12, $13
    ppacb $2, $2, $11
    pextlb $11, $2, $15
    pextub $2, $2, $15
    ppacb $3, $3, $10
    pextub $10, $3, $12
    pextlh $13, $10, $2
    pextlb $3, $3, $12
    pextlh $12, $3, $11
    pextuh $3, $3, $11
    pextuh $2, $10, $2
    sq $13, 32($7)
    addiu $5, $5, 16
    sq $3, 16($7)
    addiu $6, $6, 16
    sq $2, 48($7)
    addiu $4, $4, 16
    sq $12, 0($7)
    addiu $8, $8, -1
    bnez $8, 1b
    addiu $7, $7, 64
    ld $16, 0($29)
    ld $17, 8($29)
    ld $18, 16($29)
    ld $19, 24($29)
    ld $20, 32($29)
    jr $31
    addiu $29, $29, 48
    .end jsimd_ycc_xrgb_aligned_ps2mmi

    .p2align 6
    .globl jsimd_merged_h2v1_xrgb_aligned_ps2mmi
    .ent jsimd_merged_h2v1_xrgb_aligned_ps2mmi
jsimd_merged_h2v1_xrgb_aligned_ps2mmi:
    .p2align 3
1:
    ld $2, 0($6)
    lq $3, 64($11)
    ld $12, 0($7)
    pxor $2, $2, $3
    lq $13, 80($11)
    pxor $3, $12, $3
    lq $12, 96($11)
    pextlb $2, $2, $13
    lq $13, 0($11)
    pextlb $3, $3, $12
    pextlh $12, $3, $2
    phmadh $14, $12, $13
    pextuh $2, $3, $2
    phmadh $3, $2, $13
    lq $13, 32($11)
    psraw $14, $14, 22
    phmadh $15, $12, $13
    psraw $3, $3, 22
    phmadh $13, $2, $13
    ppach $3, $3, $14
    lq $14, 48($11)
    pmaxh $24, $3, $0
    psubh $3, $24, $3
    paddw $15, $15, $14
    paddw $13, $13, $14
    lq $14, 16($11)
    psraw $15, $15, 23
    psraw $13, $13, 23
    ppach $13, $13, $15
    phmadh $12, $12, $14
    ppacb $3, $3, $24
    phmadh $2, $2, $14
    pextlb $14, $3, $3
    psraw $12, $12, 22
    pmaxh $15, $13, $0
    psraw $2, $2, 22
    ppach $2, $2, $12
    psubh $12, $15, $13
    pextub $3, $3, $3
    ppacb $12, $12, $15
    pextlb $13, $12, $12
    pextub $12, $12, $12
    pmaxh $15, $2, $0
    psubh $2, $15, $2
    lq $24, 0($4)
    ppacb $2, $2, $15
    pextlb $15, $2, $2
    pextub $2, $2, $2
    paddub $15, $24, $15
    paddub $13, $24, $13
    psubub $12, $13, $12
    paddub $13, $24, $14
    psubub $3, $13, $3
    lq $13, 128($11)
    psubub $2, $15, $2
    pextlb $14, $3, $12
    pextlb $15, $2, $13
    pextlh $24, $14, $15
    pextub $2, $2, $13
    pextuh $13, $14, $15
    pextub $3, $3, $12
    pextlh $12, $3, $2
    pextuh $2, $3, $2
    sq $24, 0($8)
    addiu $7, $7, 8
    sq $13, 16($8)
    addiu $4, $4, 16
    sq $12, 32($8)
    addiu $10, $10, -1
    sq $2, 48($8)
    addiu $6, $6, 8
    bnez $10, 1b
    addiu $8, $8, 64
    jr $31
    nop
    .end jsimd_merged_h2v1_xrgb_aligned_ps2mmi

    .p2align 6
    .globl jsimd_merged_h2v2_xrgb_aligned_ps2mmi
    .ent jsimd_merged_h2v2_xrgb_aligned_ps2mmi
jsimd_merged_h2v2_xrgb_aligned_ps2mmi:
    addiu $29, $29, -32
    sd $16, 0($29)
    sd $17, 8($29)
    sd $18, 16($29)
    sd $19, 24($29)
    .p2align 3
1:
    lq $2, 64($11)
    ld $3, 0($6)
    ld $12, 0($7)
    lq $13, 96($11)
    pxor $3, $3, $2
    lq $14, 80($11)
    pxor $2, $12, $2
    lq $12, 0($11)
    pextlb $2, $2, $13
    pextlb $3, $3, $14
    pextlh $13, $2, $3
    lq $14, 32($11)
    phmadh $15, $13, $12
    pextuh $2, $2, $3
    phmadh $3, $2, $12
    lq $12, 48($11)
    psraw $15, $15, 22
    phmadh $24, $13, $14
    psraw $3, $3, 22
    ppach $3, $3, $15
    lq $15, 16($11)
    phmadh $14, $2, $14
    paddw $24, $24, $12
    psraw $24, $24, 23
    phmadh $13, $13, $15
    paddw $12, $14, $12
    psraw $12, $12, 23
    ppach $12, $12, $24
    phmadh $2, $2, $15
    psraw $13, $13, 22
    pmaxh $14, $12, $0
    pmaxh $15, $3, $0
    psraw $2, $2, 22
    ppach $2, $2, $13
    psubh $3, $15, $3
    ppacb $3, $3, $15
    pextlb $13, $3, $3
    pextub $3, $3, $3
    psubh $12, $14, $12
    ppacb $12, $12, $14
    lq $14, 0($4)
    pextub $15, $12, $12
    pextlb $12, $12, $12
    pmaxh $24, $2, $0
    psubh $2, $24, $2
    paddub $25, $14, $13
    ppacb $2, $2, $24
    pextlb $24, $2, $2
    lq $1, 128($11)
    pextub $2, $2, $2
    paddub $16, $14, $24
    psubub $25, $25, $3
    paddub $14, $14, $12
    psubub $14, $14, $15
    psubub $16, $16, $2
    pextlb $17, $16, $1
    pextub $18, $25, $14
    pextlb $14, $25, $14
    pextub $25, $16, $1
    lq $1, 0($5)
    pextuh $16, $14, $17
    pextuh $19, $18, $25
    pextlh $14, $14, $17
    pextlh $25, $18, $25
    sq $14, 0($8)
    paddub $13, $1, $13
    sq $25, 32($8)
    paddub $14, $1, $24
    lq $24, 128($11)
    psubub $3, $13, $3
    sq $16, 16($8)
    paddub $12, $1, $12
    sq $19, 48($8)
    psubub $12, $12, $15
    psubub $2, $14, $2
    pextlb $13, $2, $24
    pextub $2, $2, $24
    pextlb $14, $3, $12
    pextlh $15, $14, $13
    pextuh $13, $14, $13
    pextub $3, $3, $12
    pextlh $12, $3, $2
    pextuh $2, $3, $2
    sq $15, 0($9)
    addiu $10, $10, -1
    sq $12, 32($9)
    addiu $6, $6, 8
    sq $13, 16($9)
    addiu $5, $5, 16
    sq $2, 48($9)
    addiu $7, $7, 8
    addiu $9, $9, 64
    addiu $4, $4, 16
    bnez $10, 1b
    addiu $8, $8, 64
    ld $16, 0($29)
    ld $17, 8($29)
    ld $18, 16($29)
    ld $19, 24($29)
    jr $31
    addiu $29, $29, 32
    .end jsimd_merged_h2v2_xrgb_aligned_ps2mmi

    .p2align 6
    .globl jsimd_ycc_xrgb_unaligned_ps2mmi
    .ent jsimd_ycc_xrgb_unaligned_ps2mmi
jsimd_ycc_xrgb_unaligned_ps2mmi:
    addiu $29, $29, -32
    sd $16, 0($29)
    sd $17, 8($29)
    sd $18, 16($29)
    sd $19, 24($29)
    .p2align 3
1:
    ldl $2, 7($5)
    ldl $3, 15($5)
    ldr $3, 8($5)
    ldl $10, 7($6)
    ldr $10, 0($6)
    ldr $2, 0($5)
    ldl $11, 15($6)
    ldr $11, 8($6)
    pcpyld $2, $3, $2
    lq $3, 64($9)
    ldl $12, 7($4)
    pcpyld $10, $11, $10
    ldl $11, 15($4)
    pxor $2, $2, $3
    ldr $12, 0($4)
    pxor $3, $10, $3
    lq $10, 80($9)
    ldr $11, 8($4)
    lq $13, 96($9)
    pextlb $10, $2, $10
    lq $14, 0($9)
    pcpyld $11, $11, $12
    lq $12, 32($9)
    pextlb $13, $3, $13
    lq $15, 16($9)
    pextlh $24, $13, $10
    lq $25, 48($9)
    phmadh $1, $24, $14
    pextuh $10, $13, $10
    lq $13, 112($9)
    phmadh $16, $10, $12
    lq $17, 144($9)
    pextlb $13, $13, $11
    phmadh $14, $10, $14
    psraw $1, $1, 22
    phmadh $12, $24, $12
    lq $18, 144($9)
    paddw $16, $16, $25
    psraw $14, $14, 22
    ppach $14, $14, $1
    lq $1, 80($9)
    phmadh $24, $24, $15
    lq $19, 144($9)
    paddw $12, $12, $25
    lq $25, 96($9)
    phmadh $10, $10, $15
    psraw $12, $12, 23
    psraw $15, $24, 22
    pextub $2, $2, $1
    psraw $10, $10, 22
    ppach $10, $10, $15
    psraw $15, $16, 23
    ppach $12, $15, $12
    lq $15, 0($9)
    pextub $3, $3, $25
    lq $24, 32($9)
    pextuh $25, $3, $2
    pextlh $2, $3, $2
    paddsh $3, $13, $12
    pmaxh $3, $3, $18
    paddsh $12, $13, $14
    lq $14, 48($9)
    phmadh $1, $2, $24
    pmaxh $12, $12, $17
    phmadh $24, $25, $24
    paddsh $10, $13, $10
    lq $13, 16($9)
    phmadh $16, $25, $15
    pmaxh $10, $10, $19
    lq $17, 112($9)
    phmadh $15, $2, $15
    lq $18, 144($9)
    paddw $24, $24, $14
    psraw $16, $16, 22
    phmadh $2, $2, $13
    psraw $24, $24, 23
    phmadh $13, $25, $13
    psraw $15, $15, 22
    lq $25, 144($9)
    ppach $15, $16, $15
    lq $16, 144($9)
    paddw $14, $1, $14
    psraw $14, $14, 23
    lq $1, 128($9)
    ppach $14, $24, $14
    psraw $2, $2, 22
    psraw $13, $13, 22
    pextub $11, $17, $11
    ppach $2, $13, $2
    paddsh $13, $11, $15
    paddsh $14, $11, $14
    pmaxh $14, $14, $25
    paddsh $2, $11, $2
    pmaxh $11, $13, $18
    pmaxh $2, $2, $16
    ppacb $11, $11, $12
    ppacb $3, $14, $3
    pextlb $12, $11, $3
    pextub $3, $11, $3
    ppacb $2, $2, $10
    pextlb $10, $2, $1
    pextuh $11, $12, $10
    pextub $2, $2, $1
    pextuh $13, $3, $2
    pextlh $2, $3, $2
    pextlh $3, $12, $10
    pcpyud $10, $3, $3
    sdl $3, 7($7)
    sdr $10, 8($7)
    pcpyud $12, $11, $11
    sdr $3, 0($7)
    pcpyud $3, $2, $2
    sdl $11, 23($7)
    pcpyud $14, $13, $13
    sdl $12, 31($7)
    addiu $4, $4, 16
    sdl $10, 15($7)
    addiu $6, $6, 16
    sdr $12, 24($7)
    addiu $8, $8, -1
    sdr $3, 40($7)
    addiu $5, $5, 16
    sdr $11, 16($7)
    sdr $13, 48($7)
    sdr $2, 32($7)
    sdl $2, 39($7)
    sdl $13, 55($7)
    sdl $3, 47($7)
    sdl $14, 63($7)
    sdr $14, 56($7)
    bnez $8, 1b
    addiu $7, $7, 64
    ld $16, 0($29)
    ld $17, 8($29)
    ld $18, 16($29)
    ld $19, 24($29)
    jr $31
    addiu $29, $29, 32
    .end jsimd_ycc_xrgb_unaligned_ps2mmi

    .p2align 6
    .globl jsimd_merged_h2v1_xrgb_unaligned_ps2mmi
    .ent jsimd_merged_h2v1_xrgb_unaligned_ps2mmi
jsimd_merged_h2v1_xrgb_unaligned_ps2mmi:
    .p2align 3
1:
    ldl $2, 7($7)
    lq $3, 64($11)
    ldr $2, 0($7)
    ldl $12, 7($6)
    ldr $12, 0($6)
    pxor $2, $2, $3
    lq $13, 96($11)
    lq $14, 80($11)
    pxor $3, $12, $3
    lq $12, 32($11)
    pextlb $2, $2, $13
    lq $13, 0($11)
    pextlb $3, $3, $14
    pextlh $14, $2, $3
    lq $15, 48($11)
    phmadh $24, $14, $13
    pextuh $2, $2, $3
    lq $3, 16($11)
    phmadh $13, $2, $13
    phmadh $25, $2, $12
    psraw $24, $24, 22
    phmadh $12, $14, $12
    psraw $13, $13, 22
    ppach $13, $13, $24
    paddw $24, $25, $15
    phmadh $2, $2, $3
    paddw $12, $12, $15
    phmadh $3, $14, $3
    psraw $14, $24, 23
    psraw $12, $12, 23
    ppach $12, $14, $12
    psraw $3, $3, 22
    pmaxh $14, $13, $0
    psraw $2, $2, 22
    ppach $2, $2, $3
    psubh $3, $14, $13
    ldl $13, 7($4)
    ppacb $3, $3, $14
    pextub $14, $3, $3
    pmaxh $15, $12, $0
    pextlb $3, $3, $3
    ldl $24, 15($4)
    psubh $12, $15, $12
    ppacb $12, $12, $15
    ldr $24, 8($4)
    pextlb $15, $12, $12
    ldr $13, 0($4)
    pmaxh $25, $2, $0
    psubh $2, $25, $2
    ppacb $2, $2, $25
    pextub $12, $12, $12
    pextub $25, $2, $2
    lq $1, 128($11)
    pextlb $2, $2, $2
    pcpyld $13, $24, $13
    paddub $3, $13, $3
    paddub $2, $13, $2
    psubub $2, $2, $25
    paddub $13, $13, $15
    psubub $3, $3, $14
    psubub $12, $13, $12
    pextub $13, $3, $12
    pextlb $14, $2, $1
    pextub $2, $2, $1
    pextlb $3, $3, $12
    pextlh $12, $3, $14
    pextuh $3, $3, $14
    pextlh $14, $13, $2
    pextuh $2, $13, $2
    sdr $12, 0($8)
    pcpyud $13, $12, $12
    sdr $3, 16($8)
    pcpyud $15, $3, $3
    sdl $3, 23($8)
    pcpyud $3, $14, $14
    sdl $12, 7($8)
    pcpyud $12, $2, $2
    sdl $13, 15($8)
    addiu $4, $4, 16
    sdl $14, 39($8)
    addiu $10, $10, -1
    sdr $13, 8($8)
    addiu $7, $7, 8
    sdl $3, 47($8)
    addiu $6, $6, 8
    sdr $14, 32($8)
    sdl $15, 31($8)
    sdr $15, 24($8)
    sdl $2, 55($8)
    sdr $2, 48($8)
    sdr $12, 56($8)
    sdr $3, 40($8)
    sdl $12, 63($8)
    bnez $10, 1b
    addiu $8, $8, 64
    jr $31
    nop
    .end jsimd_merged_h2v1_xrgb_unaligned_ps2mmi

    .p2align 6
    .globl jsimd_merged_h2v2_xrgb_unaligned_ps2mmi
    .ent jsimd_merged_h2v2_xrgb_unaligned_ps2mmi
jsimd_merged_h2v2_xrgb_unaligned_ps2mmi:
    addiu $29, $29, -48
    sd $16, 0($29)
    sd $17, 8($29)
    sd $18, 16($29)
    sd $19, 24($29)
    sd $20, 32($29)
    sd $21, 40($29)
    .p2align 3
1:
    ldl $2, 7($6)
    lq $3, 64($11)
    ldr $2, 0($6)
    ldl $12, 7($7)
    lq $13, 80($11)
    pxor $2, $2, $3
    ldr $12, 0($7)
    lq $14, 96($11)
    pextlb $2, $2, $13
    lq $13, 0($11)
    pxor $3, $12, $3
    lq $12, 32($11)
    pextlb $3, $3, $14
    lq $14, 16($11)
    pextlh $15, $3, $2
    lq $24, 48($11)
    phmadh $25, $15, $13
    pextuh $2, $3, $2
    phmadh $3, $2, $13
    psraw $13, $25, 22
    phmadh $25, $15, $12
    psraw $3, $3, 22
    phmadh $12, $2, $12
    ppach $3, $3, $13
    paddw $13, $25, $24
    psraw $13, $13, 23
    paddw $12, $12, $24
    psraw $12, $12, 23
    ldl $24, 7($4)
    ppach $12, $12, $13
    phmadh $13, $15, $14
    ldr $24, 0($4)
    ldl $15, 15($4)
    pmaxh $25, $3, $0
    phmadh $2, $2, $14
    ldr $15, 8($4)
    psubh $3, $25, $3
    psraw $13, $13, 22
    pmaxh $14, $12, $0
    psraw $2, $2, 22
    ppach $2, $2, $13
    psubh $12, $14, $12
    ppacb $3, $3, $25
    lq $13, 128($11)
    pextlb $25, $3, $3
    ppacb $12, $12, $14
    pextlb $14, $12, $12
    pextub $3, $3, $3
    pextub $12, $12, $12
    pmaxh $1, $2, $0
    psubh $2, $1, $2
    ppacb $2, $2, $1
    pextub $1, $2, $2
    pextlb $2, $2, $2
    pcpyld $15, $15, $24
    paddub $24, $15, $14
    paddub $16, $15, $25
    psubub $24, $24, $12
    psubub $16, $16, $3
    paddub $15, $15, $2
    psubub $15, $15, $1
    pextub $17, $16, $24
    pextub $18, $15, $13
    pextlb $13, $15, $13
    pextlh $15, $17, $18
    pextlb $24, $16, $24
    pextlh $16, $24, $13
    ldl $19, 7($5)
    pextuh $13, $24, $13
    ldl $24, 15($5)
    pextuh $17, $17, $18
    ldr $24, 8($5)
    pcpyud $18, $16, $16
    ldr $19, 0($5)
    pcpyud $20, $13, $13
    sdl $16, 7($8)
    pcpyud $21, $15, $15
    sdr $16, 0($8)
    pcpyud $16, $17, $17
    sdr $13, 16($8)
    pcpyld $24, $24, $19
    sdl $18, 15($8)
    paddub $25, $24, $25
    sdl $13, 23($8)
    paddub $13, $24, $14
    sdr $18, 8($8)
    psubub $3, $25, $3
    sdl $20, 31($8)
    paddub $2, $24, $2
    lq $14, 128($11)
    psubub $2, $2, $1
    sdl $15, 39($8)
    psubub $12, $13, $12
    sdr $15, 32($8)
    pextub $13, $2, $14
    sdr $20, 24($8)
    pextlb $2, $2, $14
    sdr $21, 40($8)
    pextub $14, $3, $12
    sdl $21, 47($8)
    pextlh $15, $14, $13
    sdr $17, 48($8)
    pextlb $3, $3, $12
    sdr $16, 56($8)
    pextlh $12, $3, $2
    sdl $17, 55($8)
    pextuh $2, $3, $2
    sdl $16, 63($8)
    pextuh $3, $14, $13
    sdl $12, 7($9)
    pcpyud $13, $12, $12
    sdr $12, 0($9)
    pcpyud $12, $2, $2
    sdl $13, 15($9)
    pcpyud $14, $15, $15
    sdr $2, 16($9)
    pcpyud $24, $3, $3
    sdr $13, 8($9)
    addiu $7, $7, 8
    sdl $2, 23($9)
    addiu $6, $6, 8
    sdr $15, 32($9)
    addiu $4, $4, 16
    sdl $12, 31($9)
    addiu $10, $10, -1
    sdr $12, 24($9)
    addiu $8, $8, 64
    sdl $15, 39($9)
    addiu $5, $5, 16
    sdl $14, 47($9)
    sdr $3, 48($9)
    sdl $3, 55($9)
    sdl $24, 63($9)
    sdr $14, 40($9)
    sdr $24, 56($9)
    bnez $10, 1b
    addiu $9, $9, 64
    ld $16, 0($29)
    ld $17, 8($29)
    ld $18, 16($29)
    ld $19, 24($29)
    ld $20, 32($29)
    ld $21, 40($29)
    jr $31
    addiu $29, $29, 48
    .end jsimd_merged_h2v2_xrgb_unaligned_ps2mmi

    .p2align 6
    .globl jsimd_quantize_core_ps2mmi
    .ent jsimd_quantize_core_ps2mmi
jsimd_quantize_core_ps2mmi:
    lui $24, %hi(jconst_quantize_ps2mmi)
    addiu $24, $24, %lo(jconst_quantize_ps2mmi)
    addiu $29, $29, -80
    lq $2, 0($6)
    lq $3, 128($5)
    lq $8, 384($5)
    psrah $9, $2, 15
    lq $10, 0($5)
    pxor $2, $2, $9
    lq $11, 16($6)
    psubh $2, $2, $9
    lq $12, 0($24)
    paddh $2, $2, $3
    lq $3, 256($5)
    pmulth $10, $2, $10
    lq $13, 144($5)
    pminh $8, $2, $8
    lq $14, 16($5)
    psrah $15, $11, 15
    lq $25, 400($5)
    pxor $11, $11, $15
    pmfhl.uw $1
    pand $1, $1, $12
    psrlw $10, $10, 16
    psubh $11, $11, $15
    por $10, $10, $1
    paddh $2, $10, $2
    pmulth $2, $2, $3
    lq $3, 272($5)
    paddh $10, $11, $13
    pminh $8, $8, $10
    pminh $8, $8, $25
    pmfhl.uw $11
    pmulth $13, $10, $14
    psrlw $2, $2, 16
    pand $11, $11, $12
    por $2, $2, $11
    psrlw $11, $13, 16
    pmfhl.uw $13
    pand $13, $13, $12
    pxor $2, $2, $9
    por $11, $11, $13
    psubh $2, $2, $9
    lq $9, 32($6)
    paddh $10, $11, $10
    lq $11, 160($5)
    pmulth $3, $10, $3
    lq $10, 32($5)
    psrah $13, $9, 15
    lq $14, 416($5)
    pxor $9, $9, $13
    psubh $9, $9, $13
    sq $2, 0($4)
    paddh $2, $9, $11
    lq $9, 288($5)
    pminh $8, $8, $2
    pmfhl.uw $11
    pmulth $10, $2, $10
    pand $11, $11, $12
    psrlw $3, $3, 16
    por $3, $3, $11
    pmfhl.uw $11
    pminh $8, $8, $14
    psrlw $10, $10, 16
    pxor $3, $3, $15
    pand $11, $11, $12
    psubh $3, $3, $15
    lq $14, 48($6)
    por $10, $10, $11
    lq $11, 176($5)
    paddh $2, $10, $2
    lq $10, 48($5)
    psrah $15, $14, 15
    lq $25, 432($5)
    pxor $14, $14, $15
    pmulth $2, $2, $9
    sq $3, 16($4)
    lq $3, 304($5)
    psubh $9, $14, $15
    paddh $9, $9, $11
    pminh $8, $8, $9
    pmfhl.uw $11
    psrlw $2, $2, 16
    pmulth $10, $9, $10
    pand $11, $11, $12
    por $2, $2, $11
    pxor $2, $2, $13
    pmfhl.uw $11
    pand $11, $11, $12
    pminh $8, $8, $25
    psrlw $10, $10, 16
    psubh $2, $2, $13
    lq $13, 64($6)
    por $10, $10, $11
    lq $11, 192($5)
    paddh $9, $10, $9
    lq $10, 64($5)
    psrah $14, $13, 15
    lq $25, 448($5)
    pxor $13, $13, $14
    pmulth $3, $9, $3
    sq $2, 32($4)
    psubh $2, $13, $14
    lq $9, 320($5)
    paddh $2, $2, $11
    pminh $8, $8, $2
    pmfhl.uw $11
    pmulth $10, $2, $10
    pand $11, $11, $12
    psrlw $3, $3, 16
    por $3, $3, $11
    pmfhl.uw $11
    pxor $3, $3, $15
    pminh $8, $8, $25
    psrlw $10, $10, 16
    psubh $3, $3, $15
    lq $13, 80($6)
    pand $11, $11, $12
    lq $15, 208($5)
    por $10, $10, $11
    lq $11, 80($5)
    psrah $25, $13, 15
    pxor $13, $13, $25
    lq $1, 464($5)
    psubh $13, $13, $25
    sq $3, 48($4)
    paddh $2, $10, $2
    pmulth $2, $2, $9
    lq $3, 336($5)
    paddh $9, $13, $15
    pminh $8, $8, $9
    pminh $8, $8, $1
    psrlw $2, $2, 16
    pmfhl.uw $10
    pmulth $11, $9, $11
    pand $10, $10, $12
    por $2, $2, $10
    pxor $2, $2, $14
    pmfhl.uw $10
    psrlw $11, $11, 16
    pand $10, $10, $12
    por $10, $11, $10
    psubh $2, $2, $14
    lq $11, 96($6)
    paddh $9, $10, $9
    lq $10, 224($5)
    pmulth $3, $9, $3
    lq $9, 96($5)
    psrah $13, $11, 15
    sq $2, 64($4)
    pxor $2, $11, $13
    lq $11, 352($5)
    psubh $2, $2, $13
    lq $14, 480($5)
    paddh $2, $2, $10
    pmfhl.uw $10
    pmulth $9, $2, $9
    psrlw $3, $3, 16
    pand $10, $10, $12
    por $3, $3, $10
    pmfhl.uw $10
    pand $10, $10, $12
    pxor $3, $3, $25
    psubh $3, $3, $25
    lq $15, 112($6)
    psrlw $9, $9, 16
    lq $25, 240($5)
    por $9, $9, $10
    psrah $10, $15, 15
    sq $3, 80($4)
    paddh $3, $9, $2
    pmulth $3, $3, $11
    pminh $2, $8, $2
    pxor $8, $15, $10
    psubh $8, $8, $10
    pminh $2, $2, $14
    lq $9, 112($5)
    paddh $8, $8, $25
    lq $11, 368($5)
    pmfhl.uw $14
    lq $15, 496($5)
    pmulth $9, $8, $9
    pand $14, $14, $12
    psrlw $3, $3, 16
    por $3, $3, $14
    pmfhl.uw $14
    psrlw $9, $9, 16
    pxor $3, $3, $13
    pand $14, $14, $12
    por $9, $9, $14
    paddh $9, $9, $8
    psubh $3, $3, $13
    lq $13, 16($24)
    pmulth $9, $9, $11
    pminh $2, $2, $8
    sq $3, 96($4)
    pminh $2, $2, $15
    pcgth $7, $13, $2
    pmfhl.uw $2
    pand $2, $2, $12
    psrlw $3, $9, 16
    por $2, $3, $2
    pxor $2, $2, $10
    psubh $2, $2, $10
    sq $2, 112($4)
    pcpyud $2, $7, $7
    addiu $29, $29, 80
    jr $31
    or $2, $2, $7
    .end jsimd_quantize_core_ps2mmi

    .p2align 6
    .globl jsimd_h2v1_fancy_upsample_core_ps2mmi
    .ent jsimd_h2v1_fancy_upsample_core_ps2mmi
jsimd_h2v1_fancy_upsample_core_ps2mmi:
    lui $24, %hi(jconst_sample_ps2mmi)
    addiu $24, $24, %lo(jconst_sample_ps2mmi)
    lq $7, 0($24)
    lq $8, 16($24)
    .p2align 3
1:
    ldl $2, 7($4)
    ldr $2, 0($4)
    ldl $3, 6($4)
    ldr $3, -1($4)
    pextlb $2, $0, $2
    ldl $9, 8($4)
    psllh $10, $2, 1
    ldr $9, 1($4)
    pextlb $3, $0, $3
    ldl $11, 15($4)
    paddh $2, $10, $2
    ldl $10, 14($4)
    pextlb $9, $0, $9
    ldr $11, 8($4)
    paddh $3, $2, $3
    ldr $10, 7($4)
    paddh $3, $3, $7
    ldl $12, 16($4)
    pextlb $11, $0, $11
    ldr $12, 9($4)
    paddh $2, $2, $9
    psrlh $3, $3, 2
    pextlb $9, $0, $10
    paddh $2, $2, $8
    psrlh $2, $2, 2
    psllh $10, $11, 1
    pextlb $12, $0, $12
    paddh $10, $10, $11
    paddh $9, $10, $9
    paddh $9, $9, $7
    paddh $10, $10, $12
    paddh $10, $10, $8
    psrlh $9, $9, 2
    psrlh $10, $10, 2
    ppacb $3, $9, $3
    ppacb $2, $10, $2
    pextlb $9, $2, $3
    pextub $2, $2, $3
    sq $9, 0($5)
    sq $2, 16($5)
    addiu $4, $4, 16
    addiu $5, $5, 32
    addiu $6, $6, -1
    bnez $6, 1b
    nop
    jr $31
    nop
    .end jsimd_h2v1_fancy_upsample_core_ps2mmi

    .p2align 6
    .globl jsimd_h2v2_fancy_upsample_core_ps2mmi
    .ent jsimd_h2v2_fancy_upsample_core_ps2mmi
jsimd_h2v2_fancy_upsample_core_ps2mmi:
    addiu $29, $29, -80
    sd $16, 0($29)
    sd $17, 8($29)
    sd $18, 16($29)
    sd $19, 24($29)
    sd $20, 32($29)
    sd $21, 40($29)
    sd $22, 48($29)
    sd $23, 56($29)
    sd $30, 64($29)
    lui $24, %hi(jconst_sample_ps2mmi)
    addiu $24, $24, %lo(jconst_sample_ps2mmi)
    lq $25, 16($24)
    lq $1, 32($24)
    mtsah $0, 1
    ldl $2, 6($4)
    ldr $2, -1($4)
    ldl $3, 6($5)
    pextlb $2, $0, $2
    ldr $3, -1($5)
    psllh $24, $2, 1
    paddh $2, $24, $2
    ldl $24, 6($6)
    paddh $2, $2, $25
    ldr $24, -1($6)
    pextlb $3, $0, $3
    ldl $16, 14($4)
    paddh $10, $2, $3
    ldr $16, 7($4)
    pextlb $3, $0, $24
    paddh $11, $2, $3
    ldl $2, 14($5)
    pextlb $3, $0, $16
    ldr $2, 7($5)
    psllh $24, $3, 1
    paddh $3, $24, $3
    ldl $24, 14($6)
    paddh $3, $3, $25
    ldr $24, 7($6)
    pextlb $2, $0, $2
    paddh $12, $3, $2
    pextlb $2, $0, $24
    paddh $13, $3, $2
    qfsrv $14, $12, $10
    qfsrv $15, $13, $11
    .p2align 3
1:
    ldl $2, 22($4)
    psllh $3, $14, 1
    ldr $2, 15($4)
    paddh $3, $3, $14
    ldl $24, 22($5)
    paddh $16, $3, $10
    ldr $24, 15($5)
    psllh $17, $15, 1
    ldl $18, 22($6)
    paddh $17, $17, $15
    ldr $18, 15($6)
    paddh $19, $17, $11
    pextlb $2, $0, $2
    psrlh $16, $16, 4
    psllh $20, $2, 1
    paddh $2, $20, $2
    psrlh $19, $19, 4
    paddh $2, $2, $25
    pextlb $24, $0, $24
    ldl $20, 30($4)
    paddh $10, $2, $24
    ldr $20, 23($4)
    pextlb $24, $0, $18
    paddh $11, $2, $24
    qfsrv $2, $10, $12
    ldl $24, 30($5)
    qfsrv $18, $2, $14
    ldr $24, 23($5)
    qfsrv $21, $11, $13
    paddh $3, $3, $18
    paddh $3, $3, $1
    qfsrv $18, $21, $15
    psrlh $3, $3, 4
    ldl $22, 30($6)
    paddh $17, $17, $18
    ldr $22, 23($6)
    psllh $18, $2, 1
    paddh $17, $17, $1
    paddh $18, $18, $2
    psrlh $17, $17, 4
    paddh $23, $18, $12
    psrlh $23, $23, 4
    psllh $30, $21, 1
    paddh $30, $30, $21
    pextlb $20, $0, $20
    pextlb $24, $0, $24
    pextlb $22, $0, $22
    ppacb $16, $23, $16
    paddh $23, $30, $13
    psrlh $23, $23, 4
    ppacb $19, $23, $19
    psllh $23, $20, 1
    paddh $20, $23, $20
    paddh $20, $20, $25
    paddh $12, $20, $24
    paddh $13, $20, $22
    qfsrv $14, $12, $10
    qfsrv $2, $14, $2
    paddh $2, $18, $2
    paddh $2, $2, $1
    psrlh $2, $2, 4
    ppacb $2, $2, $3
    pextlb $3, $2, $16
    qfsrv $15, $13, $11
    sq $3, 0($7)
    pextub $2, $2, $16
    qfsrv $3, $15, $21
    sq $2, 16($7)
    paddh $2, $30, $3
    paddh $2, $2, $1
    psrlh $2, $2, 4
    ppacb $2, $2, $17
    pextlb $3, $2, $19
    sq $3, 0($8)
    pextub $2, $2, $19
    sq $2, 16($8)
    addiu $4, $4, 16
    addiu $5, $5, 16
    addiu $6, $6, 16
    addiu $7, $7, 32
    addiu $8, $8, 32
    addiu $9, $9, -1
    bnez $9, 1b
    nop
    ld $16, 0($29)
    ld $17, 8($29)
    ld $18, 16($29)
    ld $19, 24($29)
    ld $20, 32($29)
    ld $21, 40($29)
    ld $22, 48($29)
    ld $23, 56($29)
    ld $30, 64($29)
    jr $31
    addiu $29, $29, 80
    .end jsimd_h2v2_fancy_upsample_core_ps2mmi

    .p2align 6
    .globl jsimd_h2v1_upsample_core_ps2mmi
    .ent jsimd_h2v1_upsample_core_ps2mmi
jsimd_h2v1_upsample_core_ps2mmi:
    .p2align 3
1:
    lq $2, 0($4)
    lq $3, 16($4)
    lq $8, 32($4)
    pextlb $9, $2, $2
    lq $10, 48($4)
    pextub $2, $2, $2
    sq $9, 0($5)
    pextlb $9, $3, $3
    sq $2, 16($5)
    pextub $2, $3, $3
    sq $9, 32($5)
    pextlb $3, $8, $8
    sq $2, 48($5)
    pextub $2, $8, $8
    sq $3, 64($5)
    pextlb $3, $10, $10
    sq $2, 80($5)
    pextub $2, $10, $10
    sq $3, 96($5)
    addiu $4, $4, 64
    sq $2, 112($5)
    addiu $5, $5, 128
    addiu $7, $7, -1
    bnez $7, 1b
    nop
    jr $31
    nop
    .end jsimd_h2v1_upsample_core_ps2mmi

    .p2align 6
    .globl jsimd_h2v2_upsample_core_ps2mmi
    .ent jsimd_h2v2_upsample_core_ps2mmi
jsimd_h2v2_upsample_core_ps2mmi:
    .p2align 3
1:
    lq $2, 0($4)
    lq $3, 16($4)
    lq $8, 32($4)
    pextlb $9, $2, $2
    lq $10, 48($4)
    pextub $2, $2, $2
    sq $9, 0($5)
    pextlb $11, $3, $3
    sq $2, 16($5)
    pextub $3, $3, $3
    sq $9, 0($6)
    pextlb $9, $8, $8
    sq $2, 16($6)
    pextub $2, $8, $8
    sq $11, 32($5)
    pextlb $8, $10, $10
    sq $3, 48($5)
    pextub $10, $10, $10
    sq $11, 32($6)
    addiu $4, $4, 64
    sq $3, 48($6)
    addiu $7, $7, -1
    sq $9, 64($5)
    sq $2, 80($5)
    sq $9, 64($6)
    sq $2, 80($6)
    sq $8, 96($5)
    sq $10, 112($5)
    addiu $5, $5, 128
    sq $8, 96($6)
    sq $10, 112($6)
    bnez $7, 1b
    addiu $6, $6, 128
    jr $31
    nop
    .end jsimd_h2v2_upsample_core_ps2mmi

    .p2align 6
    .globl jsimd_h2v1_downsample_core_ps2mmi
    .ent jsimd_h2v1_downsample_core_ps2mmi
jsimd_h2v1_downsample_core_ps2mmi:
    lui $24, %hi(jconst_sample_ps2mmi)
    addiu $24, $24, %lo(jconst_sample_ps2mmi)
    lq $8, 48($24)
    lq $9, 64($24)
    .p2align 3
1:
    lq $2, 0($4)
    lq $3, 16($4)
    pand $10, $2, $8
    psrlh $2, $2, 8
    paddh $2, $10, $2
    paddh $2, $2, $9
    psrlh $2, $2, 1
    pand $10, $3, $8
    psrlh $3, $3, 8
    lq $11, 32($4)
    paddh $3, $10, $3
    paddh $3, $3, $9
    psrlh $3, $3, 1
    ppacb $2, $3, $2
    lq $3, 48($4)
    pand $10, $11, $8
    sq $2, 0($6)
    psrlh $2, $11, 8
    paddh $2, $10, $2
    paddh $2, $2, $9
    psrlh $2, $2, 1
    pand $10, $3, $8
    psrlh $3, $3, 8
    paddh $3, $10, $3
    paddh $3, $3, $9
    psrlh $3, $3, 1
    ppacb $2, $3, $2
    sq $2, 16($6)
    addiu $4, $4, 64
    addiu $6, $6, 32
    addiu $7, $7, -1
    bnez $7, 1b
    nop
    jr $31
    nop
    .end jsimd_h2v1_downsample_core_ps2mmi

    .p2align 6
    .globl jsimd_h2v2_downsample_core_ps2mmi
    .ent jsimd_h2v2_downsample_core_ps2mmi
jsimd_h2v2_downsample_core_ps2mmi:
    lui $24, %hi(jconst_sample_ps2mmi)
    addiu $24, $24, %lo(jconst_sample_ps2mmi)
    lq $8, 48($24)
    lq $9, 80($24)
    .p2align 3
1:
    lq $2, 0($4)
    lq $3, 0($5)
    pand $10, $2, $8
    psrlh $2, $2, 8
    paddh $2, $10, $2
    pand $10, $3, $8
    lq $11, 16($4)
    psrlh $3, $3, 8
    paddh $3, $10, $3
    paddh $2, $2, $3
    paddh $2, $2, $9
    lq $3, 16($5)
    psrlh $2, $2, 2
    pand $10, $11, $8
    psrlh $11, $11, 8
    paddh $10, $10, $11
    pand $11, $3, $8
    psrlh $3, $3, 8
    paddh $3, $11, $3
    lq $11, 32($4)
    paddh $3, $10, $3
    paddh $3, $3, $9
    psrlh $3, $3, 2
    ppacb $2, $3, $2
    lq $3, 32($5)
    pand $10, $11, $8
    sq $2, 0($6)
    psrlh $2, $11, 8
    paddh $2, $10, $2
    pand $10, $3, $8
    lq $11, 48($4)
    psrlh $3, $3, 8
    paddh $3, $10, $3
    paddh $2, $2, $3
    paddh $2, $2, $9
    lq $3, 48($5)
    psrlh $2, $2, 2
    pand $10, $11, $8
    psrlh $11, $11, 8
    paddh $10, $10, $11
    pand $11, $3, $8
    psrlh $3, $3, 8
    paddh $3, $11, $3
    paddh $3, $10, $3
    paddh $3, $3, $9
    psrlh $3, $3, 2
    ppacb $2, $3, $2
    sq $2, 16($6)
    addiu $4, $4, 64
    addiu $6, $6, 32
    addiu $7, $7, -1
    bnez $7, 1b
    addiu $5, $5, 64
    jr $31
    nop
    .end jsimd_h2v2_downsample_core_ps2mmi

    /* EE erratum: keep data away from code */
    sync.p
    nop
    nop
    nop
    nop
    nop

    .section .rodata
    .p2align 6
jconst_idct_islow_ps2mmi:
    .word 0x00000400, 0x00000400, 0x00000400, 0x00000400
    .word 0x20002000, 0x20002000, 0x20002000, 0x20002000
    .word 0xe0002000, 0xe0002000, 0xe0002000, 0xe0002000
    .word 0x115129cf, 0x115129cf, 0x115129cf, 0x115129cf
    .word 0xd6301151, 0xd6301151, 0xd6301151, 0xd6301151
    .word 0x170c170c, 0x170c170c, 0x170c170c, 0x170c170c
    .word 0x19252c63, 0x19252c63, 0x19252c63, 0x19252c63
    .word 0x08d425a1, 0x08d425a1, 0x08d425a1, 0x08d425a1
    .word 0xd39e25a1, 0xd39e25a1, 0xd39e25a1, 0xd39e25a1
    .word 0xe6dcf72d, 0xe6dcf72d, 0xe6dcf72d, 0xe6dcf72d
    .word 0x08d51925, 0x08d51925, 0x08d51925, 0x08d51925
    .word 0x25a1d39e, 0x25a1d39e, 0x25a1d39e, 0x25a1d39e
    .word 0x25a108d4, 0x25a108d4, 0x25a108d4, 0x25a108d4
    .word 0xd39de6dc, 0xd39de6dc, 0xd39de6dc, 0xd39de6dc
    .word 0x00020000, 0x00020000, 0x00020000, 0x00020000
    .word 0x80808080, 0x80808080, 0x80808080, 0x80808080
    .word 0x000029cf, 0x000029cf, 0x000029cf, 0x000029cf
    .word 0x00001151, 0x00001151, 0x00001151, 0x00001151
    .word 0x25a12c63, 0x25a12c63, 0x25a12c63, 0x25a12c63
    .word 0xf72d25a1, 0xf72d25a1, 0xf72d25a1, 0xf72d25a1
    .word 0xd39e1925, 0xd39e1925, 0xd39e1925, 0xd39e1925
    .word 0xe6dc08d4, 0xe6dc08d4, 0xe6dc08d4, 0xe6dc08d4
    .word 0x00ff00ff, 0x00ff00ff, 0x00ff00ff, 0x00ff00ff
    .globl jconst_ycc_rgb_ps2mmi
    .p2align 6
jconst_ycc_rgb_ps2mmi:
    .word 0x59bb0000, 0x59bb0000, 0x59bb0000, 0x59bb0000
    .word 0x00007169, 0x00007169, 0x00007169, 0x00007169
    .word 0xa497d3f3, 0xa497d3f3, 0xa497d3f3, 0xa497d3f3
    .word 0x006ce1fa, 0x006ce1fa, 0x006ce1fa, 0x006ce1fa
    .word 0x80808080, 0x80808080, 0x80808080, 0x80808080
    .word 0x48484848, 0x48484848, 0x48484848, 0x48484848
    .word 0x5b5b5b5b, 0x5b5b5b5b, 0x5b5b5b5b, 0x5b5b5b5b
    .word 0x7f7f7f7f, 0x7f7f7f7f, 0x7f7f7f7f, 0x7f7f7f7f
    .word 0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff
    .word 0x7f007f00, 0x7f007f00, 0x7f007f00, 0x7f007f00
    .globl jconst_ycc_bgr_ps2mmi
    .p2align 6
jconst_ycc_bgr_ps2mmi:
    .word 0x00007169, 0x00007169, 0x00007169, 0x00007169
    .word 0x59bb0000, 0x59bb0000, 0x59bb0000, 0x59bb0000
    .word 0xa497d3f3, 0xa497d3f3, 0xa497d3f3, 0xa497d3f3
    .word 0x006ce1fa, 0x006ce1fa, 0x006ce1fa, 0x006ce1fa
    .word 0x80808080, 0x80808080, 0x80808080, 0x80808080
    .word 0x48484848, 0x48484848, 0x48484848, 0x48484848
    .word 0x5b5b5b5b, 0x5b5b5b5b, 0x5b5b5b5b, 0x5b5b5b5b
    .word 0x7f7f7f7f, 0x7f7f7f7f, 0x7f7f7f7f, 0x7f7f7f7f
    .word 0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff
    .word 0x7f007f00, 0x7f007f00, 0x7f007f00, 0x7f007f00
    .p2align 6
jconst_quantize_ps2mmi:
    .word 0xffff0000, 0xffff0000, 0xffff0000, 0xffff0000
    .word 0x00020002, 0x00020002, 0x00020002, 0x00020002
    .p2align 6
jconst_sample_ps2mmi:
    .word 0x00010001, 0x00010001, 0x00010001, 0x00010001
    .word 0x00020002, 0x00020002, 0x00020002, 0x00020002
    .word 0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff
    .word 0x00ff00ff, 0x00ff00ff, 0x00ff00ff, 0x00ff00ff
    .word 0x00010000, 0x00010000, 0x00010000, 0x00010000
    .word 0x00020001, 0x00020001, 0x00020001, 0x00020001
