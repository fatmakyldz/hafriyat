// Ajan 5 — İstanbul ilçe haritasının görsel ölçüleri ve renkleri.
// Görsel yerleşimdir (oyun dengesi değil); gömülü sayı taramasından muaftır.
import 'package:material_ui/material_ui.dart';

/// Harita renkleri: deniz koyu mavi-asfalt, kara toprak tonları.
abstract final class DistrictMapColors {
  static const sea = Color(0xFF16222D);
  static const seaEdge = Color(0xFF2A3A48);

  /// Komşu ilçeler ayırt edilsin diye üç toprak tonu dönüşümlü kullanılır.
  static const land = [Color(0xFF6F5440), Color(0xFF64503D), Color(0xFF775C45)];
  static const landBorder = Color(0xFF2B211A);

  /// Seçim doluyken seçilemeyen ilçeler: toprak tonu denize bu oranda karışır.
  static const dimBlend = 0.4;

  /// Zaten çalışılan ilçe (şube var).
  static const owned = Color(0xFF4F6470);
  static const ownedBorder = Color(0xFF8FB3C4);

  static const selected = Color(0xFFFFC20E);
  static const selectedBorder = Color(0xFFFFE07A);

  static const labelText = Color(0xFFF4F1EA);
  static const labelDimText = Color(0xFFB9AFA4);
  static const labelHalo = Color(0xE6140F0B);
  static const labelSelectedText = Color(0xFF1E1F22);
  static const star = Color(0xFFFFC20E);
  static const starEdge = Color(0xFF1E1F22);

  static const overlay = Color(0xD91E1F22);
  static const attribution = Color(0xFFC9CED6);

  /// Mahalle katmanı (Aşama 8): ince açık sınır, seçili mahalle sarı.
  static const neighborhoodBorder = Color(0x80F4F1EA);
  static const neighborhoodSelectedFill = Color(0x33FFC20E);
  static const neighborhoodLabelText = Color(0xFFE4DDD2);

  /// Harita işaretleri: şantiye, ihale/teklif, proje, keşif.
  static const markerSite = Color(0xFFFFC20E);
  static const markerTender = Color(0xFF8FB3C4);
  static const markerProject = Color(0xFF7FC97F);
  static const markerSurvey = Color(0xFFE58E4F);
  static const markerSurveyDone = Color(0xFFD9C7B0);
  static const markerEdge = Color(0xFF1E1F22);
  static const markerGlyph = Color(0xFF1E1F22);
}

abstract final class DistrictMapSizes {
  static const radius = 10.0;
  static const border = 1.0;

  /// Kontur kalınlıkları (ekran pikseli; yakınlaştırmayla değişmez).
  static const stroke = 0.7;
  static const selectedStroke = 2.2;
  static const ownedStroke = 1.4;

  /// Etiketler (ekran pikseli).
  static const label = 11.0;
  static const labelSelected = 12.0;
  static const labelHalo = 2.6;
  static const labelPadH = 4.0;
  static const labelPadV = 1.0;
  static const labelRadius = 4.0;
  static const labelGap = 2.0;

  /// İlçenin ekrandaki alanı bunun altındaysa adı gizlenir (seçili / önerilen hariç).
  static const labelMinAreaPx = 950.0;

  static const star = 6.0;
  static const starInner = 0.45;

  /// Boş denize dokununca en yakın etikete bu kadar mesafe içinde seçilir.
  static const tapSlop = 16.0;

  static const minScale = 1.0;
  static const maxScale = 8.0;

  static const chipGap = 6.0;
  static const chipPadH = 8.0;
  static const chipPadV = 4.0;
  static const chipIcon = 14.0;
  static const chipText = 11.0;
  static const attributionText = 9.0;
  static const infoMaxWidth = 170.0;

  /// Etiketlerin kaçındığı köşeler: görünüm düğmesi (sağ üst) ve atıf (sağ alt).
  static const chipZoneWidth = 150.0;
  static const chipZoneHeight = 40.0;
  static const infoZoneHeight = 64.0;
  static const attributionWidth = 100.0;
  static const attributionHeight = 20.0;

  // ── Aşama 8: harita gezgini ve mahalle katmanı ────────────────────
  /// Gezginde daha çok yakınlaşılır (mahalleler küçük).
  static const explorerMaxScale = 28.0;

  /// Bir harita biriminin ekran pikseli bunun üstündeyse mahalleler çizilir.
  static const neighborhoodMinPxPerUnit = 2600.0;

  /// Mahallenin ekrandaki alanı bunun altındaysa adı gizlenir.
  static const neighborhoodLabelMinAreaPx = 1600.0;
  static const neighborhoodStroke = 0.6;
  static const neighborhoodSelectedStroke = 2.0;
  static const neighborhoodLabel = 9.5;

  /// İşaret: dairenin yarıçapı ve simge boyu (ekran pikseli).
  static const marker = 7.5;
  static const markerGlyph = 10.0;
  static const markerEdge = 1.4;
  static const markerGap = 1.5;

  /// İşaret dizisi etiket noktasının bu kadar üstünde durur (ad noktaya oturur).
  static const markerLift = 6.5;

  /// Gezgin bilgi kartının genişliği (etiketler bu şeritten kaçınır).
  static const explorerCardWidth = 236.0;
  static const explorerLegendIcon = 12.0;

  /// Seçili mahalle kartın sağında en az bu kadar boşlukla görünsün.
  static const revealMargin = 64.0;

  /// Gezgin ipucunun etiketlerden ayrılan alanı (sol alt).
  static const explorerHint = Size(440, 34);
}

/// Açılış görünümü: kentsel alan (Avcılar–Pendik / Tuzla), normalize harita koordinatı.
abstract final class DistrictMapViews {
  static const urban = Rect.fromLTRB(0.335, 0.30, 0.775, 0.48);
  static const animation = Duration(milliseconds: 380);

  /// Bu ölçeğin üstünde "Tüm İstanbul", altında "Merkez" düğmesi gösterilir.
  static const zoomedScale = 1.15;

  /// Gezginde ilçeye yakınlaşırken çevresine bırakılan pay (en uzun kenarın oranı).
  static const districtZoomPad = 0.08;
}

/// Fiyat çarpanı → ₺ / ₺₺ / ₺₺₺ eşikleri.
abstract final class DistrictPriceTiers {
  static const two = 0.97;
  static const three = 1.15;
}

/// Önerilen 3'lü: haritada birbirine komşu, ortalama fiyatı dengeli,
/// dar sokağı ve kayası az ilçeler.
abstract final class DistrictSuggestion {
  static const targetPriceMult = 1.05;
  static const narrowPenalty = 0.04;
  static const rockPenalty = 0.2;

  /// İki ilçenin sınır noktaları bu kadar yakınsa komşu sayılır (normalize).
  static const adjacencyEps = 0.0035;
}
