import 'package:flutter_test/flutter_test.dart';
import 'package:notas_gestos/detector_agitado.dart';

void main() {
  final t0 = DateTime(2026, 1, 1, 12, 0, 0);

  test('en reposo no detecta sacudida', () {
    final d = DetectorAgitado();
    expect(d.procesar(0, 0, 0, t0), isFalse);
    expect(d.procesar(0.1, -0.2, 0.3, t0.add(const Duration(milliseconds: 20))),
        isFalse);
  });

  test('una lectura por encima del umbral es sacudida', () {
    final d = DetectorAgitado();
    expect(d.procesar(20, 0, 0, t0), isTrue);
  });

  test('el módulo combina los tres ejes', () {
    final d = DetectorAgitado();
    // Ningún eje llega a 15, pero √(10²+10²+10²) ≈ 17,3 sí.
    expect(d.procesar(10, 10, 10, t0), isTrue);
  });

  test('un valor justo en el umbral no cuenta (debe superarlo)', () {
    final d = DetectorAgitado(umbral: 5);
    expect(d.procesar(3, 4, 0, t0), isFalse); // módulo = 5
  });

  test('segunda sacudida dentro de la pausa se ignora', () {
    final d = DetectorAgitado();
    expect(d.procesar(20, 0, 0, t0), isTrue);
    expect(d.procesar(20, 0, 0, t0.add(const Duration(milliseconds: 500))),
        isFalse);
  });

  test('sacudida pasada la pausa vuelve a detectarse', () {
    final d = DetectorAgitado();
    expect(d.procesar(20, 0, 0, t0), isTrue);
    expect(d.procesar(20, 0, 0, t0.add(const Duration(milliseconds: 1500))),
        isTrue);
  });

  test('umbral y pausa configurables', () {
    final d = DetectorAgitado(umbral: 25, pausa: const Duration(seconds: 2));
    expect(d.procesar(20, 0, 0, t0), isFalse); // bajo el umbral de 25
    expect(d.procesar(30, 0, 0, t0), isTrue);
    expect(d.procesar(30, 0, 0, t0.add(const Duration(milliseconds: 1500))),
        isFalse); // aún dentro de 2 s
    expect(d.procesar(30, 0, 0, t0.add(const Duration(seconds: 2))), isTrue);
  });
}
