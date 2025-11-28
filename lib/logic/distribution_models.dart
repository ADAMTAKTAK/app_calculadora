import 'dart:math';
import 'math_utils.dart';

// --- ENUM (Corregido) ---
enum IntervalType {
  xGtXi,                // P(x > xi)
  xLtXi,                // P(x < xi)
  xGteXi,               // P(x >= xi)
  xLteXi,               // P(x <= xi)
  betweenExclusive,     // P(xi < x < xj)
  betweenInclusive,     // P(xi <= x <= xj)
  betweenLeftInclusive, // P(xi <= x < xj)
  betweenRightInclusive // P(xi < x <= xj)
}

// --- CLASE BASE ---
abstract class ProbabilityDistribution {
  String get name;
  bool get isContinuous;

  double pdf(double x);
  double cdf(double x);

  double calculateQuery(IntervalType type, double xi, [double xj = 0]) {
    switch (type) {
      case IntervalType.xLteXi: 
        return cdf(xi);
      case IntervalType.xLtXi:  
        return isContinuous ? cdf(xi) : cdf(xi - 1);
      case IntervalType.xGtXi:  
        return 1.0 - cdf(xi);
      case IntervalType.xGteXi: 
        double lower = isContinuous ? xi : xi - 1;
        return 1.0 - cdf(lower);
      case IntervalType.betweenInclusive: 
        double lowerBound = isContinuous ? xi : xi - 1;
        return cdf(xj) - cdf(lowerBound);
      case IntervalType.betweenExclusive: 
        double upperBound = isContinuous ? xj : xj - 1;
        return cdf(upperBound) - cdf(xi);
      case IntervalType.betweenLeftInclusive: 
        double lowerBound = isContinuous ? xi : xi - 1;
        double upperBound = isContinuous ? xj : xj - 1;
        return cdf(upperBound) - cdf(lowerBound);
      case IntervalType.betweenRightInclusive: 
         return cdf(xj) - cdf(xi);
    }
  }
}

// --- CLASES ESPECÍFICAS (Asegúrate de que estén aquí) ---

class BinomialDistribution extends ProbabilityDistribution {
  final int n;
  final double p;
  BinomialDistribution({required this.n, required this.p});
  @override String get name => "Binomial";
  @override bool get isContinuous => false;
  @override
  double pdf(double x) {
    int k = x.round();
    if (k < 0 || k > n) return 0.0;
    return MathUtils.combinations(n, k) * pow(p, k) * pow(1 - p, n - k);
  }
  @override
  double cdf(double x) {
    int k = x.floor();
    if (k < 0) return 0.0;
    if (k >= n) return 1.0;
    double sum = 0;
    for (int i = 0; i <= k; i++) {
      sum += pdf(i.toDouble());
}    return sum;
  }
}

class PoissonDistribution extends ProbabilityDistribution {
  final double lambda;
  PoissonDistribution({required this.lambda});
  @override String get name => "Poisson";
  @override bool get isContinuous => false;
  @override
  double pdf(double x) {
    int k = x.round();
    if (k < 0) return 0.0;
    return (pow(lambda, k) * exp(-lambda)) / MathUtils.factorial(k);
  }
  @override
  double cdf(double x) {
    int k = x.floor();
    if (k < 0) return 0.0;
    double sum = 0;
    for (int i = 0; i <= k; i++) {
      sum += pdf(i.toDouble());
}    return sum;
  }
}

class HypergeometricDistribution extends ProbabilityDistribution {
  final int N; final int K; final int n;
  HypergeometricDistribution({required this.N, required this.K, required this.n});
  @override String get name => "Hipergeométrica";
  @override bool get isContinuous => false;
  @override
  double pdf(double x) {
    int k = x.round();
    if (k < max(0, n - (N - K)) || k > min(n, K)) return 0.0;
    return (MathUtils.combinations(K, k) * MathUtils.combinations(N - K, n - k)) / MathUtils.combinations(N, n);
  }
  @override
  double cdf(double x) {
    int k = x.floor();
    int minK = max(0, n - (N - K));
    if (k < minK) return 0.0;
    double sum = 0;
    for (int i = minK; i <= k; i++) {
      sum += pdf(i.toDouble());
}    return min(1.0, sum);
  }
}

class NormalDistribution extends ProbabilityDistribution {
  final double mu; final double sigma;
  NormalDistribution({required this.mu, required this.sigma});
  @override String get name => "Normal";
  @override bool get isContinuous => true;
  @override
  double pdf(double x) {
    return (1.0 / (sigma * sqrt(2 * pi))) * exp(-0.5 * pow((x - mu) / sigma, 2));
  }
  @override
  double cdf(double x) {
    return 0.5 * (1 + MathUtils.erf((x - mu) / (sigma * sqrt(2))));
  }
}