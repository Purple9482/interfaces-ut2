import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'detector_agitado.dart';

void main() => runApp(const NotasGestosApp());

class NotasGestosApp extends StatelessWidget {
  const NotasGestosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notas con gestos',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const PantallaNotas(),
    );
  }
}

class Nota {
  Nota(this.id, this.texto);
  final int id;
  final String texto;
}

/// Nota borrada junto con la posición que ocupaba.
class _Borrada {
  _Borrada(this.nota, this.posicion);
  final Nota nota;
  final int posicion;
}

class PantallaNotas extends StatefulWidget {
  const PantallaNotas({super.key});

  @override
  State<PantallaNotas> createState() => _PantallaNotasState();
}

class _PantallaNotasState extends State<PantallaNotas> {
  final List<Nota> _notas = [];
  final TextEditingController _campo = TextEditingController();
  final DetectorAgitado _detector = DetectorAgitado();

  int _siguienteId = 0;
  _Borrada? _ultimaBorrada;

  bool _gestoActivo = false;
  StreamSubscription<UserAccelerometerEvent>? _suscripcion;

  @override
  void initState() {
    super.initState();
    // Después del primer frame, para poder mostrar un SnackBar si falla.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _activarGesto();
    });
  }

  // ---------------------------------------------------------------- notas

  void _anadir() {
    final texto = _campo.text.trim();
    if (texto.isEmpty) return;
    setState(() => _notas.add(Nota(_siguienteId++, texto)));
    _campo.clear();
  }

  void _borrar(int indice) {
    final nota = _notas[indice];
    setState(() {
      _notas.removeAt(indice);
      _ultimaBorrada = _Borrada(nota, indice);
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Nota borrada'),
          action: SnackBarAction(
            label: 'Deshacer',
            onPressed: () => _restaurar(),
          ),
        ),
      );
  }

  /// Recupera la última nota borrada en su posición. Si no hay nada que
  /// deshacer, no hace nada. Sirve tanto para el botón como para el gesto.
  void _restaurar({bool porGesto = false}) {
    final borrada = _ultimaBorrada;
    if (borrada == null) return;
    setState(() {
      final pos = borrada.posicion.clamp(0, _notas.length);
      _notas.insert(pos, borrada.nota);
      _ultimaBorrada = null;
    });
    if (porGesto) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Nota recuperada al agitar')),
        );
    } else {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
    }
  }

  // --------------------------------------------------------------- sensor

  void _activarGesto() {
    if (_suscripcion != null) return;
    try {
      _suscripcion = userAccelerometerEventStream(
        samplingPeriod: SensorInterval.gameInterval,
      ).listen(
        (e) {
          final sacudida =
              _detector.procesar(e.x, e.y, e.z, DateTime.now());
          if (sacudida && _ultimaBorrada != null) {
            _restaurar(porGesto: true);
          }
        },
        onError: (Object _) => _sinAcelerometro(),
      );
      setState(() => _gestoActivo = true);
    } catch (_) {
      _sinAcelerometro();
    }
  }

  void _desactivarGesto() {
    _suscripcion?.cancel();
    _suscripcion = null;
    if (mounted) setState(() => _gestoActivo = false);
  }

  void _sinAcelerometro() {
    _desactivarGesto();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(
        content: Text('Este dispositivo no tiene acelerómetro'),
      ));
  }

  @override
  void dispose() {
    _suscripcion?.cancel();
    _campo.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------ interfaz

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notas'),
        actions: [
          Tooltip(
            message: _gestoActivo
                ? 'Gesto activo: agita el móvil para recuperar la última '
                    'nota borrada'
                : 'Gesto desactivado: usa el botón Deshacer',
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Icon(
                _gestoActivo ? Icons.vibration : Icons.do_not_disturb_on_outlined,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SwitchListTile(
            title: const Text('Agitar para deshacer'),
            subtitle: const Text('Agita el móvil para recuperar la última nota borrada'),
            value: _gestoActivo,
            onChanged: (activar) =>
                activar ? _activarGesto() : _desactivarGesto(),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _campo,
                    decoration: const InputDecoration(
                      labelText: 'Nueva nota',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _anadir(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: 'Añadir nota',
                  icon: const Icon(Icons.add),
                  onPressed: _anadir,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _notas.isEmpty
                ? const Center(child: Text('No hay notas'))
                : ListView.builder(
                    itemCount: _notas.length,
                    itemBuilder: (context, i) {
                      final nota = _notas[i];
                      return Dismissible(
                        key: ValueKey(nota.id),
                        background: Container(
                          color: Colors.red.shade100,
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.only(left: 16),
                          child: const Icon(Icons.delete_outline),
                        ),
                        secondaryBackground: Container(
                          color: Colors.red.shade100,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 16),
                          child: const Icon(Icons.delete_outline),
                        ),
                        onDismissed: (_) => _borrar(i),
                        child: ListTile(
                          title: Text(nota.texto),
                          trailing: IconButton(
                            tooltip: 'Borrar nota',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _borrar(i),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
