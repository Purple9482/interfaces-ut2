/// Órdenes que entiende la app. Dart puro: no depende de Flutter.
enum Comando { anadir, borrar, leer, ayuda, desconocido }

/// Sinónimos ya normalizados (minúsculas y sin tildes) de cada orden.
const Map<Comando, Set<String>> _sinonimos = {
  Comando.anadir: {'anadir', 'anade', 'nuevo', 'crear'},
  Comando.borrar: {'borrar', 'borra', 'eliminar', 'quitar'},
  Comando.leer: {'leer', 'lee', 'cuantos', 'lista'},
  Comando.ayuda: {'ayuda', 'comandos'},
};

const Map<String, String> _sinTildes = {
  'á': 'a',
  'é': 'e',
  'í': 'i',
  'ó': 'o',
  'ú': 'u',
  'ü': 'u',
  'ñ': 'n',
};

/// Pasa a minúsculas y quita tildes (la ñ pasa a n, así «añade» == «anade»).
String normalizar(String texto) {
  final minusculas = texto.toLowerCase();
  final sb = StringBuffer();
  for (final c in minusculas.split('')) {
    sb.write(_sinTildes[c] ?? c);
  }
  return sb.toString();
}

/// Interpreta una frase dicha por el usuario.
///
/// Busca la orden como palabra completa dentro de la frase, de modo que
/// «por favor añade uno» es [Comando.anadir]. Si aparecen varias órdenes,
/// gana la que se dijo primero. Cualquier otra cosa es [Comando.desconocido].
Comando interpretarComando(String texto) {
  final palabras = normalizar(texto)
      .split(RegExp(r'[^a-z0-9]+'))
      .where((p) => p.isNotEmpty);

  for (final palabra in palabras) {
    for (final entrada in _sinonimos.entries) {
      if (entrada.value.contains(palabra)) return entrada.key;
    }
  }
  return Comando.desconocido;
}
