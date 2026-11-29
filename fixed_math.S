.section .text

/* =========================================================================
 * int32_t asm_add(int32_t a, int32_t b)
 * Entradas: a2 = a, a3 = b | Salida: a2 = a + b
 * ========================================================================= */
.align 4
.global asm_add
.type asm_add, @function
asm_add:
    entry a1, 32
    add   a2, a2, a3
    retw.n

/* =========================================================================
 * int32_t asm_sub(int32_t a, int32_t b)
 * Entradas: a2 = a, a3 = b | Salida: a2 = a - b
 * ========================================================================= */
.align 4
.global asm_sub
.type asm_sub, @function
asm_sub:
    entry a1, 32
    sub   a2, a2, a3
    retw.n

/* =========================================================================
 * int32_t asm_mult(int32_t a, int32_t b)  [Formato Q16.16]
 * Calcula ((int64_t)a * (int64_t)b) >> 16 usando producto de 64 bits
 * ========================================================================= */
.align 4
.global asm_mult
.type asm_mult, @function
asm_mult:
    entry a1, 32
    mull  a4, a2, a3        // a4 = 32 bits bajos del producto
    mulsh a5, a2, a3        // a5 = 32 bits altos (con signo) del producto
    srli  a4, a4, 16        // Desplaza los 16 bits superiores de la parte baja
    slli  a5, a5, 16        // Desplaza los 16 bits inferiores de la parte alta
    or    a2, a4, a5        // Combina ambos para formar el resultado Q16.16
    retw.n

/* =========================================================================
 * int32_t asm_divide(int32_t a, int32_t b)  [Formato Q16.16]
 * Calcula (((int64_t)a) << 16) / b mediante división binaria de 48 bits
 * ========================================================================= */
.align 4
.global asm_divide
.type asm_divide, @function
asm_divide:
    entry a1, 32
    beqz  a3, .Ldiv_zero    // Protección contra división entre cero

    xor   a6, a2, a3        // Bit 31 de a6 guarda el signo final del cociente

    bgez  a2, .La_pos       // |a|
    neg   a2, a2
.La_pos:
    bgez  a3, .Lb_pos       // |b|
    neg   a3, a3
.Lb_pos:

    movi  a7, 0             // a7 = residuo parcial (rem)
    movi  a8, 0             // a8 = cociente acumulado (quot)
    movi  a9, 48            // a9 = contador de 48 bits (32 bits de |a| + 16 ceros)

.Ldiv_loop:
    srli  a10, a2, 31       // Extrae el bit más significativo de a2
    slli  a7, a7, 1         // rem <<= 1
    or    a7, a7, a10       // rem |= bit_entrante
    slli  a2, a2, 1         // Desplaza dividendo a la izquierda (mete 0s tras 32 ciclos)
    slli  a8, a8, 1         // quot <<= 1

    bltu  a7, a3, .Lskip_sub // Si rem < |b|, no se resta
    sub   a7, a7, a3        // rem -= |b|
    addi  a8, a8, 1         // quot |= 1
.Lskip_sub:
    addi  a9, a9, -1
    bnez  a9, .Ldiv_loop

    bgez  a6, .Ldiv_done    // Aplica el signo original si a y b tenían signos opuestos
    neg   a8, a8
.Ldiv_done:
    mov   a2, a8
    retw.n

.Ldiv_zero:
    movi  a2, 0
    retw.n