/// Validador de cédula ecuatoriana (Algoritmo Módulo 10).
class ValidadorCedula {
  /// Valida matemáticamente una cédula de identidad ecuatoriana.
  static bool validar(String cedula) {
    String limpia = cedula.trim();
    if (limpia.length != 10) return false;

    // Verificar que todos sean dígitos
    if (RegExp(r'^\d{10}$').hasMatch(limpia) == false) return false;

    // Validar código de provincia (primeros dos dígitos entre 01 y 24)
    final provincia = int.tryParse(limpia.substring(0, 2));
    if (provincia == null || provincia < 1 || provincia > 24) return false;

    // Coeficientes para el algoritmo módulo 10
    final coeficientes = [2, 1, 2, 1, 2, 1, 2, 1, 2];
    int suma = 0;

    for (int i = 0; i < 9; i++) {
      int digito = int.parse(limpia[i]);
      int producto = digito * coeficientes[i];
      if (producto >= 10) producto -= 9;
      suma += producto;
    }

    int digitoVerificador = int.parse(limpia[9]);
    int decenaSuperior = ((suma + 9) ~/ 10) * 10;
    int resultado = decenaSuperior - suma;
    if (resultado == 10) resultado = 0;

    return resultado == digitoVerificador;
  }
}
