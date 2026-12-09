import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'comandos.dart';
import 'lista_elementos.dart';

void main() => runApp(const ListaVozApp());

class ListaVozApp extends StatelessWidget {
  const ListaVozApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lista por voz',
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: const PantallaLista(),
    );
  }
}

class PantallaLista extends StatefulWidget {
  const PantallaLista({super.key});

  @override
  State<PantallaLista> createState() => _PantallaListaState();
}

class _PantallaListaState extends State<PantallaLista> {
  final SpeechToText _voz = SpeechToText();
  final FlutterTts _tts = FlutterTts();
  final ListaElementos _lista = ListaElementos();

  bool _vozDisponible = false;
  bool _escuchando = false;
  String _transcripcion = '';
  String _ultimaOrden = '—';
  String _motivoSinVoz = 'Comprobando el micrófono…';

  @override
  void initState() {
    super.initState();
    _iniciarVoz();
  }

  Future<void> _iniciarVoz() async {
    // La síntesis se configura aparte: si falla, el resto sigue funcionando.
    try {
      await _tts.setLanguage('es-ES');
    } catch (_) {}

    var disponible = false;
    try {
      // initialize() pide el permiso de micrófono la primera vez.
      disponible = await _voz.initialize(
        onStatus: _alCambiarEstado,
        onError: (error) {
          if (!mounted) return;
          setState(() => _escuchando = false);
        },
      );
    } catch (_) {
      disponible = false;
    }
    if (!mounted) return;
    setState(() {
      _vozDisponible = disponible;
      _motivoSinVoz = disponible
          ? ''
          : 'Micrófono desactivado: no hay permiso de micrófono o el '
              'dispositivo no tiene servicio de reconocimiento de voz. '
              'Puedes usar los botones.';
    });
  }

  void _alCambiarEstado(String estado) {
    if (!mounted) return;
    setState(() => _escuchando = _voz.isListening);
  }

  Future<void> _hablar(String texto) async {
    try {
      await _tts.speak(texto);
    } catch (_) {
      // Sin voz de síntesis, el texto sigue mostrándose en pantalla.
    }
  }

  Future<void> _alternarEscucha() async {
    if (_voz.isListening) {
      await _voz.stop();
      return;
    }
    // Evita que el reconocimiento oiga la respuesta hablada anterior.
    await _tts.stop();
    setState(() {
      _transcripcion = '';
      _escuchando = true;
    });
    await _voz.listen(
      onResult: _alRecibirResultado,
      localeId: 'es_ES',
      listenFor: const Duration(seconds: 5),
    );
  }

  void _alRecibirResultado(SpeechRecognitionResult resultado) {
    setState(() => _transcripcion = resultado.recognizedWords);
    if (resultado.finalResult) {
      _tratarFrase(resultado.recognizedWords);
    }
  }

  void _tratarFrase(String frase) {
    if (frase.trim().isEmpty) {
      _avisar('No he oído nada. Di «ayuda» para oír las órdenes');
      return;
    }
    final comando = interpretarComando(frase);
    if (comando == Comando.desconocido) {
      _avisar('No he entendido «$frase». Di «ayuda» para oír las órdenes');
      return;
    }
    _ejecutar(comando);
  }

  void _avisar(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensaje)));
  }

  /// Ejecuta una orden venga de la voz o de un botón.
  void _ejecutar(Comando comando) {
    if (comando == Comando.desconocido) return;
    late final String respuesta;
    setState(() {
      respuesta = switch (comando) {
        Comando.anadir => _lista.anadir(),
        Comando.borrar => _lista.borrar(),
        Comando.leer => _lista.leer(),
        _ => textoAyuda,
      };
      _ultimaOrden = _nombre(comando);
    });
    _hablar(respuesta);
  }

  String _nombre(Comando c) => switch (c) {
        Comando.anadir => 'Añadir',
        Comando.borrar => 'Borrar',
        Comando.leer => 'Leer',
        Comando.ayuda => 'Ayuda',
        Comando.desconocido => '—',
      };

  @override
  void dispose() {
    _voz.stop();
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final items = _lista.items;

    return Scaffold(
      appBar: AppBar(title: const Text('Lista por voz')),
      body: SafeArea(
        child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: items.isEmpty
                  ? const Center(child: Text('La lista está vacía'))
                  : ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (_, i) => ListTile(
                        leading: const Icon(Icons.check_circle_outline),
                        title: Text(items[i]),
                      ),
                    ),
            ),
            const Divider(),
            // Transcripción y última orden. liveRegion avisa a los lectores
            // de pantalla cuando cambia el texto.
            Semantics(
              liveRegion: true,
              child: Text(
                _transcripcion.isEmpty
                    ? (_escuchando ? 'Escuchando…' : 'Pulsa el micrófono y habla')
                    : '«$_transcripcion»',
                style: tema.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Última orden: $_ultimaOrden',
              style: tema.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Center(
              child: IconButton.filled(
                iconSize: 40,
                tooltip: !_vozDisponible
                    ? 'Micrófono no disponible'
                    : (_escuchando ? 'Dejar de escuchar' : 'Hablar'),
                style: IconButton.styleFrom(
                  backgroundColor: _escuchando ? Colors.red : null,
                  foregroundColor: _escuchando ? Colors.white : null,
                ),
                icon: Icon(_escuchando ? Icons.mic : Icons.mic_none),
                onPressed: _vozDisponible ? _alternarEscucha : null,
              ),
            ),
            if (!_vozDisponible)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _motivoSinVoz,
                  style: tema.textTheme.bodySmall
                      ?.copyWith(color: tema.colorScheme.error),
                  textAlign: TextAlign.center,
                ),
              ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                FilledButton.tonalIcon(
                  onPressed: () => _ejecutar(Comando.anadir),
                  icon: const Icon(Icons.add),
                  label: const Text('Añadir'),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => _ejecutar(Comando.borrar),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Borrar'),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => _ejecutar(Comando.leer),
                  icon: const Icon(Icons.record_voice_over_outlined),
                  label: const Text('Leer'),
                ),
              ],
            ),
          ],
        ),
      ),
      ),
    );
  }
}
