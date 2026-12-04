import 'package:shared_preferences/shared_preferences.dart';

import '../dominio/almacen.dart';

/// Guarda localmente el álbum y el mejor puntaje, sin internet ni servidor.
class AlmacenPrefs implements AlmacenColeccion {
  static const _claveIds = 'capturados';
  static const _claveMejor = 'mejor_puntaje';

  @override
  Future<Set<String>> cargarCapturados() async {
    final preferencias = await SharedPreferences.getInstance();
    return (preferencias.getStringList(_claveIds) ?? const <String>[]).toSet();
  }

  @override
  Future<void> guardarCapturados(Set<String> ids) async {
    final preferencias = await SharedPreferences.getInstance();
    await preferencias.setStringList(_claveIds, ids.toList());
  }

  @override
  Future<int> cargarMejorPuntaje() async =>
      (await SharedPreferences.getInstance()).getInt(_claveMejor) ?? 0;

  @override
  Future<void> guardarMejorPuntaje(int puntos) async {
    await (await SharedPreferences.getInstance()).setInt(_claveMejor, puntos);
  }
}
