/// Lógica de la lista (Dart puro) para poder probarla sin interfaz.
/// Los elementos se llaman «Elemento 1», «Elemento 2»... según su posición.
class ListaElementos {
  final List<String> _items = [];

  List<String> get items => List.unmodifiable(_items);
  int get cantidad => _items.length;

  /// Añade un elemento y devuelve la frase que debe decirse.
  String anadir() {
    final numero = _items.length + 1;
    _items.add('Elemento $numero');
    return 'Añadido el elemento $numero';
  }

  /// Borra el último elemento y devuelve la frase que debe decirse.
  String borrar() {
    if (_items.isEmpty) return 'La lista está vacía';
    final numero = _items.length;
    _items.removeLast();
    return 'Borrado el elemento $numero';
  }

  /// Dice cuántos elementos hay.
  String leer() {
    final n = _items.length;
    if (n == 1) return 'Hay 1 elemento';
    return 'Hay $n elementos';
  }
}

const String textoAyuda =
    'Puedes decir: añadir, para crear un elemento; borrar, para quitar el '
    'último; leer, para saber cuántos hay; o ayuda, para oír esto otra vez.';
