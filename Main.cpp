// =============================================================================
// main.cpp  –  Entrada/salida en C++; cálculo en ensamblador (euclid.asm)
// IC3101 Arquitectura de Computadoras – Proyecto 1
// Primer semestre 2026
// Compilar con Visual Studio / cl.exe + ml64.exe
// =============================================================================
#include <iostream>
#include <cstdint>

// Prototipo de la función ensambladora principal
extern "C" int64_t calcularInverso(int64_t a, int64_t p, int64_t* result);

int main()
{
    int64_t a = 0, p = 0, resultado = 0;

    std::cout << "=== Inverso Multiplicativo Modular (Zp) ===" << std::endl;
    std::cout << "Ingrese el valor de a: ";
    std::cin >> a;
    std::cout << "Ingrese el valor de p (primo): ";
    std::cin >> p;

    int64_t exito = calcularInverso(a, p, &resultado);

    if (exito == 1) {
        std::cout << "El inverso de " << a
            << " modulo " << p
            << " es: " << resultado << std::endl;
    }
    else {
        std::cout << "El numero no tiene inverso multiplicativo modular" << std::endl;
    }

    return 0;
}