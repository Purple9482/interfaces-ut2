import 'package:flutter_test/flutter_test.dart';
import 'package:lista_voz/comandos.dart';
import 'package:lista_voz/lista_elementos.dart';

void main() {
  group('interpretarComando', () {
    test('reconoce la orden básica de cada comando', () {
      expect(interpretarComando('añadir'), Comando.anadir);
      expect(interpretarComando('borrar'), Comando.borrar);
      expect(interpretarComando('leer'), Comando.leer);
      expect(interpretarComando('ayuda'), Comando.ayuda);
    });

    test('no distingue mayúsculas ni tildes', () {
      expect(interpretarComando('Añade'), Comando.anadir);
      expect(interpretarComando('anade'), Comando.anadir);
      expect(interpretarComando('AÑADIR'), Comando.anadir);
      expect(interpretarComando('¿CUÁNTOS?'), Comando.leer);
    });

    test('acepta sinónimos de añadir', () {
      for (final s in ['nuevo', 'crear', 'añade']) {
        expect(interpretarComando(s), Comando.anadir, reason: s);
      }
    });

    test('acepta sinónimos de borrar', () {
      for (final s in ['borra', 'eliminar', 'quitar']) {
        expect(interpretarComando(s), Comando.borrar, reason: s);
      }
    });

    test('acepta sinónimos de leer y de ayuda', () {
      for (final s in ['lee', 'cuántos', 'lista']) {
        expect(interpretarComando(s), Comando.leer, reason: s);
      }
      expect(interpretarComando('comandos'), Comando.ayuda);
    });

    test('reconoce la orden dentro de una frase', () {
      expect(interpretarComando('por favor añade uno'), Comando.anadir);
      expect(interpretarComando('quiero borrar el último'), Comando.borrar);
    });

    test('lo desconocido y el texto vacío son desconocido', () {
      expect(interpretarComando('hola'), Comando.desconocido);
      expect(interpretarComando(''), Comando.desconocido);
      expect(interpretarComando('   '), Comando.desconocido);
    });

    test('solo cuenta palabras completas', () {
      expect(interpretarComando('ayudante'), Comando.desconocido);
    });
  });

  group('ListaElementos', () {
    test('añadir numera los elementos', () {
      final l = ListaElementos();
      expect(l.anadir(), 'Añadido el elemento 1');
      expect(l.anadir(), 'Añadido el elemento 2');
      expect(l.cantidad, 2);
    });

    test('borrar quita el último y avisa si está vacía', () {
      final l = ListaElementos();
      expect(l.borrar(), 'La lista está vacía');
      l.anadir();
      l.anadir();
      expect(l.borrar(), 'Borrado el elemento 2');
      expect(l.cantidad, 1);
    });

    test('leer usa singular y plural', () {
      final l = ListaElementos();
      expect(l.leer(), 'Hay 0 elementos');
      l.anadir();
      expect(l.leer(), 'Hay 1 elemento');
      l.anadir();
      expect(l.leer(), 'Hay 2 elementos');
    });
  });
}
