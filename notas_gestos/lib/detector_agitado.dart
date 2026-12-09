import 'dart:math' as math;

/// Detecta una sacudida a partir de lecturas del acelerómetro.
/// Dart puro: el instante se recibe por parámetro para poder probar la pausa
/// sin esperar.
class DetectorAgitado {
  DetectorAgitado({
    this.umbral = 15,
    this.pausa = const Duration(seconds: 1),
  });

  /// Módulo de la aceleración (m/s²) que hay que superar.
  final double umbral;

  /// Tiempo durante el que se ignoran lecturas tras una sacudida.
  final Duration pausa;

  DateTime? _ultimaSacudida;

  /// Procesa una lectura y devuelve true si es una sacudida nueva.
  bool procesar(double x, double y, double z, DateTime instante) {
    final ultima = _ultimaSacudida;
    if (ultima != null && instante.difference(ultima) < pausa) {
      return false; // dentro de la pausa: el mismo gesto no cuenta dos veces
    }
    final modulo = math.sqrt(x * x + y * y + z * z);
    if (modulo > umbral) {
      _ultimaSacudida = instante;
      return true;
    }
    return false;
  }
}
