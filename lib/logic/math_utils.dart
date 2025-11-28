import 'dart:math';

class MathUtils {
  // Factorial recursivo con caché (Memoization) para eficiencia
  static final Map<int, double> _factorialCache = {0: 1, 1: 1};

  static double factorial(int n) {
    if (n < 0) throw Exception("Factorial no definido para negativos");
    if (_factorialCache.containsKey(n)) return _factorialCache[n]!;
    double result = 1;
    for (int i = 2; i <= n; i++) {
      result *= i;
    }
    _factorialCache[n] = result;
    return result;
  }

  // Combinatoria (nCr)
  static double combinations(int n, int k) {
    if (k < 0 || k > n) return 0;
    // Usamos logaritmos para evitar desbordamiento en números grandes si fuera necesario,
    // pero para esta app móvil simple, la fórmula directa con doubles suele bastar hasta n=170.
    return factorial(n) / (factorial(k) * factorial(n - k));
  }

  // Aproximación de la función Error (erf) para la distribución Normal
  // Usamos la aproximación de Abramowitz y Stegun (precisión alta)
  static double erf(double x) {
    // Constantes
    const double a1 =  0.254829592;
    const double a2 = -0.284496736;
    const double a3 =  1.421413741;
    const double a4 = -1.453152027;
    const double a5 =  1.061405429;
    const double p  =  0.3275911;

    // Guardar el signo
    int sign = 1;
    if (x < 0) {
      sign = -1;
      x = x.abs();
    }

    // Fórmula A&S 7.1.26
    double t = 1.0 / (1.0 + p * x);
    double y = 1.0 - (((((a5 * t + a4) * t) + a3) * t + a2) * t + a1) * t * exp(-x * x);

    return sign * y;
  }
}