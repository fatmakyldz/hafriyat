// Ajan 5 — İstanbul ilçe şeması: her ilçenin kareli haritadaki yaklaşık yeri.
// Görsel yerleşimdir (oyun dengesi değil); gömülü sayı taramasından muaftır.
// (sütun, satır): sütun batıdan doğuya, satır kuzeyden güneye. Her yaka kendi ızgarası.

abstract final class DistrictMapGrid {
  static const europeColumns = 8;
  static const anatoliaColumns = 5;
  static const rows = 5;

  static const cells = <String, (int, int)>{
    // Avrupa yakası
    'catalca': (1, 0),
    'arnavutkoy': (3, 0),
    'eyupsultan': (5, 0),
    'sariyer': (7, 0),
    'basaksehir': (3, 1),
    'sultangazi': (4, 1),
    'gaziosmanpasa': (5, 1),
    'kagithane': (6, 1),
    'besiktas': (7, 1),
    'buyukcekmece': (1, 2),
    'esenyurt': (2, 2),
    'bagcilar': (3, 2),
    'esenler': (4, 2),
    'bayrampasa': (5, 2),
    'sisli': (6, 2),
    'beyoglu': (7, 2),
    'silivri': (0, 3),
    'beylikduzu': (1, 3),
    'avcilar': (2, 3),
    'kucukcekmece': (3, 3),
    'bahcelievler': (4, 3),
    'gungoren': (5, 3),
    'zeytinburnu': (6, 3),
    'fatih': (7, 3),
    'bakirkoy': (4, 4),
    // Anadolu yakası
    'beykoz': (0, 0),
    'sile': (3, 0),
    'uskudar': (0, 1),
    'umraniye': (1, 1),
    'cekmekoy': (2, 1),
    'kadikoy': (0, 2),
    'atasehir': (1, 2),
    'sancaktepe': (2, 2),
    'maltepe': (1, 3),
    'kartal': (2, 3),
    'sultanbeyli': (3, 3),
    'pendik': (3, 4),
    'tuzla': (4, 4),
  };
}

/// Fiyat çarpanı → ₺ / ₺₺ / ₺₺₺ eşikleri.
abstract final class DistrictPriceTiers {
  static const two = 0.97;
  static const three = 1.15;
}

/// Önerilen 3'lü: komşu (ızgarada en çok 1 kare arayla), ortalama fiyatı dengeli,
/// dar sokağı ve kayası az ilçeler.
abstract final class DistrictSuggestion {
  static const maxCellDistance = 1;
  static const targetPriceMult = 1.05;
  static const narrowPenalty = 0.04;
  static const rockPenalty = 0.2;
}
