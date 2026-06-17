.code


; Modulo: esMultiplo
; Verifica si a es multiplo de p
; Parametros por pila:
;   [rbp+16] = a
;   [rbp+24] = p

esMultiplo PROC
    push    rbp              ; guardar frame anterior
    mov     rbp, rsp         ; establecer nuevo frame
    push    rbx              ; preservar rbx 

    mov     rax, [rbp+16]    ; rax = a 
    mov     rbx, [rbp+24]    ; rbx = p 
    cqo                      ; extender signo rax, rdx:rax (necesario para idiv)
    idiv    rbx              ; divide rdx:rax entre rbx; rdx = residuo de a/p
    xor     rax, rax         ; limpiar rax (ponerlo en 0)
    test    rdx, rdx         ; verificar si el residuo es 0
    setz    al               ; al = 1 si rdx==0 (es multiplo), 0 si no

    pop     rbx              ; restaurar rbx
    pop     rbp              ; restaurar frame anterior
    ret                      ; regresar al llamador
esMultiplo ENDP


; Modulo: mcd
; Calcula el Maximo Comun Divisor de a y b
; Parametros por pila:
;   [rbp+16] = a
;   [rbp+24] = b

mcd PROC
    push    rbp              ; guardar frame anterior
    mov     rbp, rsp         ; establecer nuevo frame
    push    rbx              ; preservar rbx
    push    r12              ; preservar r12

    mov     r12, [rbp+16]    ; r12 = a
    mov     rbx, [rbp+24]    ; rbx = b

mcd_loop:
    test    rbx, rbx         ; verificar si b == 0
    jz      mcd_done         ; si b == 0, terminar; mcd = r12
    mov     rax, r12         ; rax = a 
    cqo                      ; extender signo rax -> rdx:rax
    idiv    rbx              ; rdx = a mod b
    mov     r12, rbx         ; a = b
    mov     rbx, rdx         ; b = a mod b
    jmp     mcd_loop         ; repetir hasta que b == 0

mcd_done:
    mov     rax, r12         ; retornar mcd en rax

    pop     r12              ; restaurar r12
    pop     rbx              ; restaurar rbx
    pop     rbp              ; restaurar frame anterior
    ret                      ; regresar al llamador
mcd ENDP

; MODULO: euclideano
; Implementa el Algoritmo Extendido de Euclides
; Encuentra x tal que (a*x) mod p = 1
; Parametros por pila:
;   [rbp+16] = a0
;   [rbp+24] = b0 
;   [rbp+32] = donde se guarda el inverso
;   [rbp+40] = coeficiente y, no se usa al final
; Variables locales:
;   [rbp- 8] = a          (copia de trabajo de a)
;   [rbp-16] = b          (copia de trabajo de b)
;   [rbp-24] = x1         (coeficiente x anterior)
;   [rbp-32] = x2         (coeficiente x actual)
;   [rbp-40] = y1         (coeficiente y anterior)
;   [rbp-48] = y2         (coeficiente y actual)
;   [rbp-56] = q          (cociente en cada iteracion)
;   [rbp-64] = r          (residuo en cada iteracion)
;   [rbp-72] = b0_local   (copia de b0 para ajuste final)


euclideano PROC
    push    rbp              ; guardar frame anterior
    mov     rbp, rsp         ; establecer nuevo frame
    sub     rsp, 72          ; reservar espacio para 9 variables locales
    push    rbx              ; preservar registros callee-saved
    push    r12
    push    r13
    push    r14
    push    r15

    mov     rax, [rbp+16]    ; rax = a0
    mov     rbx, [rbp+24]    ; rbx = b0
    mov     [rbp-72], rbx    ; guardar b0 para ajuste final de x

    test    rbx, rbx         ; verificar si b0 == 0
    jnz     euc_init         ; si b0 != 0, ir a inicializar variables

    ; Caso base: b == 0 
    mov     r12, [rbp+32]    ; r12 = puntero a x_out
    mov     r13, [rbp+40]    ; r13 = puntero a y_out
    mov     qword ptr [r12], 1   ; *x_out = 1
    mov     qword ptr [r13], 0   ; *y_out = 0
    mov     rax, [rbp+16]    ; retornar a0 como mcd
    jmp     euc_fin          ; saltar al final

euc_init:
    ; Inicializar variables
    mov     [rbp-8],  rax    ; a = a0
    mov     [rbp-16], rbx    ; b = b0
    mov     qword ptr [rbp-24], 0   ; x1 = 0
    mov     qword ptr [rbp-32], 1   ; x2 = 1
    mov     qword ptr [rbp-40], 1   ; y1 = 1
    mov     qword ptr [rbp-48], 0   ; y2 = 0

euc_while:
    ; Condicion del while: b > 0 
    mov     rax, [rbp-16]    ; rax = b
    test    rax, rax         ; verificar si b == 0
    jle     euc_end_while    ; si b <= 0, salir del while

    ; q = cociente(a,b);  r = residuo(a,b)
    mov     rax, [rbp-8]     ; rax = a
    cqo                      ; extender signo
    idiv    qword ptr [rbp-16]   ; rax = cociente, rdx = residuo
    mov     [rbp-56], rax    ; guardar q (cociente)
    mov     [rbp-64], rdx    ; guardar r (residuo)

    ; x = x2 - q*x1 
    mov     rax, [rbp-56]    ; rax = q
    imul    rax, [rbp-24]    ; rax = q * x1
    mov     rbx, [rbp-32]    ; rbx = x2
    sub     rbx, rax         ; rbx = x2 - q*x1  (nuevo x)

    ; y = y2 - q*y1
    mov     rax, [rbp-56]    ; rax = q
    imul    rax, [rbp-40]    ; rax = q * y1
    mov     r12, [rbp-48]    ; r12 = y2
    sub     r12, rax         ; r12 = y2 - q*y1  (nuevo y)

    ; a = b;  b = r;  x2 = x1
    mov     rax, [rbp-16]    ; rax = b
    mov     [rbp-8],  rax    ; a = b
    mov     rax, [rbp-64]    ; rax = r
    mov     [rbp-16], rax    ; b = r
    mov     rax, [rbp-24]    ; rax = x1
    mov     [rbp-32], rax    ; x2 = x1

    ; x1 = x;  y2 = y1;  y1 = y 
    mov     [rbp-24], rbx    ; x1 = nuevo x
    mov     rax, [rbp-40]    ; rax = y1
    mov     [rbp-48], rax    ; y2 = y1
    mov     [rbp-40], r12    ; y1 = nuevo y

    jmp     euc_while        ; volver al inicio del while

euc_end_while:
    ; Al salir del while: d=a, y=y2, x=x2
    mov     r14, [rbp-8]     ; r14 = a = mcd
    mov     r15, [rbp-48]    ; r15 = y2
    mov     rbx, [rbp-32]    ; rbx = x2 (candidato a inverso)

    ; Si x2 < 0: ajustar sumando b0 
    test    rbx, rbx         ; verificar si x2 < 0
    jge     euc_no_ajuste    ; si x2 >= 0, no ajustar
    add     rbx, [rbp-72]    ; x = x2 + b0 (hacer positivo)

euc_no_ajuste:
    ; Escribir resultados via punteros 
    mov     r12, [rbp+32]    ; r12 = puntero x_out
    mov     [r12], rbx       ; *x_out = x (el inverso)
    mov     r13, [rbp+40]    ; r13 = puntero y_out
    mov     [r13], r15       ; *y_out = y
    mov     rax, r14         ; retornar mcd en rax

euc_fin:
    pop     r15              ; restaurar registros en orden inverso
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    add     rsp, 72          ; liberar variables locales
    pop     rbp              ; restaurar frame anterior
    ret                      ; regresar al llamador
euclideano ENDP

; Modulo: calcularInverso
; Orquestador principal; llamado desde C++
; Recibe por registros (Windows x64 ABI):
;   rcx = a
;   rdx = p
;   r8  = puntero a result (donde se guarda el inverso)
; Mueve los parametros a la pila y llama a los submodulos
; Variables locales:
;   [rbp- 8] = a
;   [rbp-16] = p
;   [rbp-24] = puntero result
;   [rbp-32] = x (inverso candidato)
;   [rbp-40] = y (coeficiente y)
;   [rbp-48] = d (mcd resultado)
; Retorna: rax = 1 si existe inverso, rax = 0 si no existe


calcularInverso PROC
    push    rbp              ; guardar frame anterior
    mov     rbp, rsp         ; establecer nuevo frame
    sub     rsp, 48          ; reservar espacio para 6 variables locales
    push    rbx              ; preservar registros callee-saved
    push    r12
    push    r13

    ; Mover parametros de registros a pila local 
    mov     [rbp-8],  rcx    ; guardar a
    mov     [rbp-16], rdx    ; guardar p
    mov     [rbp-24], r8     ; guardar puntero result

    ; Llamar esMultiplo(a, p) pasando parametros por pila 
    mov     rax, [rbp-16]    ; rax = p
    push    rax              ; apilar p (segundo parametro)
    mov     rax, [rbp-8]     ; rax = a
    push    rax              ; apilar a (primer parametro)
    call    esMultiplo       ; llamar al modulo
    add     rsp, 16          ; limpiar los 2 parametros de la pila (2 x 8 bytes)

    test    rax, rax         ; verificar si es multiplo
    jz      ci_puede         ; si NO es multiplo, puede tener inverso

    ; a es multiplo de p: no tiene inverso 
    xor     rax, rax         ; retornar 0 (sin inverso)
    jmp     ci_fin

ci_puede:
    ; Llamar euclideano(a, p, &x, &y) pasando parametros por pila
    lea     r12, [rbp-32]    ; r12 = direccion de x local
    lea     r13, [rbp-40]    ; r13 = direccion de y local

    push    r13              ; apilar &y (cuarto parametro)
    push    r12              ; apilar &x (tercer parametro)
    mov     rax, [rbp-16]    ; rax = p
    push    rax              ; apilar p (segundo parametro)
    mov     rax, [rbp-8]     ; rax = a
    push    rax              ; apilar a (primer parametro)
    call    euclideano       ; llamar al modulo
    add     rsp, 32          ; limpiar los 4 parametros (4 x 8 bytes)

    mov     [rbp-48], rax    ; guardar mcd retornado

    ; Verificar si mcd == 1 (condicion para que exista inverso) 
    cmp     qword ptr [rbp-48], 1
    jne     ci_sin_inverso   ; si mcd != 1, no hay inverso

    ; Escribir inverso en el puntero result 
    mov     rax, [rbp-32]    ; rax = x (el inverso encontrado)
    mov     rbx, [rbp-24]    ; rbx = puntero result
    mov     [rbx], rax       ; *result = x
    mov     rax, 1           ; retornar 1 (exito)
    jmp     ci_fin

ci_sin_inverso:
    xor     rax, rax         ; retornar 0 (sin inverso)

ci_fin:
    pop     r13              ; restaurar registros en orden inverso
    pop     r12
    pop     rbx
    add     rsp, 48          ; liberar variables locales
    pop     rbp              ; restaurar frame anterior
    ret                      ; regresar a C++
calcularInverso ENDP

END