class ArgentinaUtils {
  /// Valida un CUIT o CUIL según el algoritmo oficial Módulo 11 de AFIP / ARCA
  static bool isValidCuit(String? raw) {
    if (raw == null) return false;
    final clean = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (clean.length != 11) return false;

    final prefix = clean.substring(0, 2);
    const validPrefixes = ['20', '23', '24', '27', '30', '33', '34'];
    if (!validPrefixes.contains(prefix)) return false;

    const multipliers = [5, 4, 3, 2, 7, 6, 5, 4, 3, 2];
    int sum = 0;
    for (int i = 0; i < 10; i++) {
      sum += int.parse(clean[i]) * multipliers[i];
    }

    final mod = sum % 11;
    int expectedCheckDigit;
    if (mod == 0) {
      expectedCheckDigit = 0;
    } else if (mod == 1) {
      if (prefix == '20') {
        expectedCheckDigit = 9;
      } else {
        expectedCheckDigit = 4;
      }
    } else {
      expectedCheckDigit = 11 - mod;
    }

    final actualCheckDigit = int.parse(clean[10]);
    return actualCheckDigit == expectedCheckDigit;
  }

  /// Formatea un CUIT como XX-XXXXXXXX-X
  static String formatCuit(String? raw) {
    if (raw == null) return '';
    final clean = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (clean.length < 11) return raw;
    return '${clean.substring(0, 2)}-${clean.substring(2, 10)}-${clean.substring(10, 11)}';
  }

  /// Valida un número de DNI argentino (generalmente 7 u 8 dígitos numéricos)
  static bool isValidDni(String? raw) {
    if (raw == null) return false;
    final clean = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (clean.length < 7 || clean.length > 8) return false;
    final num = int.tryParse(clean);
    return num != null && num > 1000000 && num < 100000000;
  }

  /// Formatea DNI con puntos (ej: 34.567.890)
  static String formatDni(String? raw) {
    if (raw == null) return '';
    final clean = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (clean.length < 7) return raw;
    if (clean.length == 7) {
      return '${clean.substring(0, 1)}.${clean.substring(1, 4)}.${clean.substring(4)}';
    }
    return '${clean.substring(0, 2)}.${clean.substring(2, 5)}.${clean.substring(5)}';
  }

  /// Categorías tributarias argentinas reconocidas ante AFIP/ARCA
  static const List<String> taxCategories = [
    "Monotributo",
    "Responsable Inscripto",
    "IVA Exento",
    "Consumidor Final",
    "Pequeño Contribuyente Social"
  ];

  /// Rubros de obras y servicios en Argentina
  static const List<String> companyIndustries = [
    "Construcción y Obras Civiles",
    "Infraestructura Vial y Pavimentación",
    "Instalaciones Eléctricas y Alumbrado Público",
    "Saneamiento, Cloacas y Red de Agua",
    "Arquitectura y Urbanismo",
    "Mantenimiento Urbano y Espacios Verdes",
    "Ingeniería Hidráulica y Geotecnia",
    "Telecomunicaciones y Conectividad",
    "Servicios Generales y Proveeduría"
  ];

  /// Preguntas de seguridad predefinidas para recuperación de cuentas
  static const List<String> securityQuestions = [
    "¿Cuál es el nombre de tu primera escuela primaria?",
    "¿En qué ciudad nació tu madre?",
    "¿Cuál fue el modelo de tu primer auto o bicicleta?",
    "¿Cuál es tu equipo de fútbol o club de barrio favorito?",
    "¿Cuál es el nombre de tu primera mascota?"
  ];
}
