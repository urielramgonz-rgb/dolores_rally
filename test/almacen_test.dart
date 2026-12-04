import 'package:dolores_rally/datos/almacen_prefs.dart';
import 'package:dolores_rally/dominio/almacen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('AlmacenMemoria', () {
    test('inicia vacío y sin mejor puntaje', () async {
      final almacen = AlmacenMemoria();
      expect(await almacen.cargarCapturados(), isEmpty);
      expect(await almacen.cargarMejorPuntaje(), 0);
    });

    test('guarda identificadores y mejor puntaje', () async {
      final almacen = AlmacenMemoria();
      await almacen.guardarCapturados({'hidalgo', 'allende'});
      await almacen.guardarMejorPuntaje(150);
      expect(await almacen.cargarCapturados(), {'hidalgo', 'allende'});
      expect(await almacen.cargarMejorPuntaje(), 150);
    });

    test('devuelve copias para no exponer el estado interno', () async {
      final almacen = AlmacenMemoria();
      final ids = {'hidalgo'};
      await almacen.guardarCapturados(ids);
      ids.add('allende');
      expect(await almacen.cargarCapturados(), {'hidalgo'});
    });
  });

  test(
    'AlmacenPrefs conserva ids y puntaje usando preferencias locales',
    () async {
      SharedPreferences.setMockInitialValues({});
      final almacen = AlmacenPrefs();
      await almacen.guardarCapturados({'hidalgo', 'josefa'});
      await almacen.guardarMejorPuntaje(250);
      expect(await almacen.cargarCapturados(), {'hidalgo', 'josefa'});
      expect(await almacen.cargarMejorPuntaje(), 250);
    },
  );
}
