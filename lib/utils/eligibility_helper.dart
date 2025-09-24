/// Utilidades para obtener "jugadores elegibles" desde la Tabla General
/// sin tocar tu layout:
/// - Filtra y arma un Set<String> con los playerId que SÍ guardaron quiniela
///   (asume que tu Tabla General ya oculta a los que no guardaron).
class EligibilityHelper {
  /// Extrae los IDs visibles en la tabla (ya filtrada).
  /// Adapta la función [idOf] a tu modelo de fila de tabla.
  static Set<String> extractEligibleIds<T>(List<T> visibleRows, String Function(T) idOf) {
    final s = <String>{};
    for (final r in visibleRows) {
      final id = idOf(r);
      if (id.isNotEmpty) s.add(id);
    }
    return s;
  }
}
