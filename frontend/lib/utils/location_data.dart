class LocationData {
  static const List<String> countries = ["Argentina", "Uruguay", "Chile"];

  /// Las 24 jurisdicciones de la República Argentina según Censo INDEC 2022
  static const List<String> argentinaProvinces = [
    "Buenos Aires",
    "Ciudad Autónoma de Buenos Aires",
    "Catamarca",
    "Chaco",
    "Chubut",
    "Córdoba",
    "Corrientes",
    "Entre Ríos",
    "Formosa",
    "Jujuy",
    "La Pampa",
    "La Rioja",
    "Mendoza",
    "Misiones",
    "Neuquén",
    "Río Negro",
    "Salta",
    "San Juan",
    "San Luis",
    "Santa Cruz",
    "Santa Fe",
    "Santiago del Estero",
    "Tierra del Fuego, Antártida e Islas del Atlántico Sur",
    "Tucumán",
  ];

  static const Map<String, List<String>> provinces = {
    "Argentina": argentinaProvinces,
    "Uruguay": ["Montevideo", "Canelones", "Maldonado"],
    "Chile": ["Santiago", "Valparaíso", "Concepción"]
  };

  /// Localidades principales precargadas por provincia para fallback offline / rápido
  static const Map<String, List<String>> localities = {
    "Ciudad Autónoma de Buenos Aires": [
      "Comuna 1", "Comuna 2", "Comuna 3", "Comuna 4", "Comuna 5",
      "Comuna 6", "Comuna 7", "Comuna 8", "Comuna 9", "Comuna 10",
      "Comuna 11", "Comuna 12", "Comuna 13", "Comuna 14", "Comuna 15"
    ],
    "Buenos Aires": [
      "La Plata", "Mar del Plata", "Bahía Blanca", "San Isidro", "Vicente López",
      "Tigre", "Quilmes", "Avellaneda", "Lanús", "Lomas de Zamora", "Morón",
      "San Martín", "Tres de Febrero", "Pilar", "Campana", "Zárate", "Tandil",
      "Olavarría", "Pergamino", "Junín", "San Nicolás"
    ],
    "Catamarca": ["San Fernando del Valle de Catamarca", "Andalgalá", "Belén", "Tinogasta", "Santa María"],
    "Chaco": ["Resistencia", "Presidencia Roque Sáenz Peña", "Villa Ángela", "Barranqueras", "Fontana"],
    "Chubut": ["Rawson", "Comodoro Rivadavia", "Puerto Madryn", "Trelew", "Esquel"],
    "Córdoba": ["Córdoba Capital", "Villa Carlos Paz", "Río Cuarto", "Villa María", "San Francisco", "Alta Gracia", "Bell Ville"],
    "Corrientes": ["Corrientes Capital", "Goya", "Paso de los Libres", "Curuzú Cuatiá", "Mercedes", "Bella Vista"],
    "Entre Ríos": ["Paraná", "Concordia", "Gualeguaychú", "Concepción del Uruguay", "Villaguay", "Chajarí"],
    "Formosa": ["Formosa Capital", "Clorinda", "Pirané", "El Colorado", "Las Lomitas"],
    "Jujuy": ["San Salvador de Jujuy", "Palpalá", "San Pedro de Jujuy", "Libertador General San Martín", "Humahuaca", "Tilcara"],
    "La Pampa": ["Santa Rosa", "General Pico", "General Acha", "Toay", "Eduardo Castex"],
    "La Rioja": ["La Rioja Capital", "Chilecito", "Aimogasta", "Chamical", "Chepes"],
    "Mendoza": ["Mendoza Capital", "Godoy Cruz", "Guaymallén", "Las Heras", "Maipú", "San Rafael", "Luján de Cuyo", "San Martín"],
    "Misiones": ["Posadas", "Oberá", "Eldorado", "Puerto Iguazú", "Apóstoles", "Leandro N. Alem"],
    "Neuquén": ["Neuquén Capital", "San Martín de los Andes", "Cutral Có", "Plaza Huincul", "Zapala", "Villa La Angostura"],
    "Río Negro": ["Viedma", "San Carlos de Bariloche", "General Roca", "Cipolletti", "Villa Regina"],
    "Salta": ["Salta Capital", "San Ramón de la Nueva Orán", "Tartagal", "Cafayate", "General Güemes", "Rosario de la Frontera"],
    "San Juan": ["San Juan Capital", "Rawson", "Rivadavia", "Chimbas", "Santa Lucía", "Pocito", "Caucete"],
    "San Luis": ["San Luis Capital", "Villa Mercedes", "Merlo", "La Punta", "Juana Koslay"],
    "Santa Cruz": ["Río Gallegos", "Caleta Olivia", "El Calafate", "Pico Truncado", "Puerto Deseado"],
    "Santa Fe": ["Santa Fe Capital", "Rosario", "Rafaela", "Venado Tuerto", "Reconquista", "Santo Tomé", "Villa Gobernador Gálvez"],
    "Santiago del Estero": ["Santiago del Estero Capital", "La Banda", "Termas de Río Hondo", "Frías", "Añatuya"],
    "Tierra del Fuego, Antártida e Islas del Atlántico Sur": ["Ushuaia", "Río Grande", "Tolhuin"],
    "Tucumán": ["San Miguel de Tucumán", "Yerba Buena", "Tafí Viejo", "Banda del Río Salí", "Concepción", "Aguilares"]
  };

  /// Coordenadas geográficas representativas de cabeceras y capitales de Argentina
  static const Map<String, Map<String, double>> coordinates = {
    "Buenos Aires": {"lat": -34.9215, "lng": -57.9545}, // La Plata
    "Ciudad Autónoma de Buenos Aires": {"lat": -34.6037, "lng": -58.3816},
    "Catamarca": {"lat": -28.4696, "lng": -65.7852},
    "Chaco": {"lat": -27.4514, "lng": -58.9867},
    "Chubut": {"lat": -43.3002, "lng": -65.1023},
    "Córdoba": {"lat": -31.4201, "lng": -64.1888},
    "Corrientes": {"lat": -27.4692, "lng": -58.8306},
    "Entre Ríos": {"lat": -31.7333, "lng": -60.5333},
    "Formosa": {"lat": -26.1852, "lng": -58.1754},
    "Jujuy": {"lat": -24.1858, "lng": -65.2995},
    "La Pampa": {"lat": -36.6209, "lng": -64.2913},
    "La Rioja": {"lat": -29.4131, "lng": -66.8558},
    "Mendoza": {"lat": -32.8908, "lng": -68.8272},
    "Misiones": {"lat": -27.3671, "lng": -55.8961},
    "Neuquén": {"lat": -38.9516, "lng": -68.0591},
    "Río Negro": {"lat": -40.8135, "lng": -62.9967},
    "Salta": {"lat": -24.7859, "lng": -65.4117},
    "San Juan": {"lat": -31.5375, "lng": -68.5364},
    "San Luis": {"lat": -33.2950, "lng": -66.3356},
    "Santa Cruz": {"lat": -51.6226, "lng": -69.2181},
    "Santa Fe": {"lat": -31.6333, "lng": -60.7000},
    "Santiago del Estero": {"lat": -27.7951, "lng": -64.2615},
    "Tierra del Fuego, Antártida e Islas del Atlántico Sur": {"lat": -54.8019, "lng": -68.3030},
    "Tucumán": {"lat": -26.8083, "lng": -65.2176},
    "Rosario": {"lat": -32.9468, "lng": -60.6393},
    "Córdoba Capital": {"lat": -31.4201, "lng": -64.1888},
    "default": {"lat": -34.6037, "lng": -58.3816} // Obelisco, CABA
  };
}
