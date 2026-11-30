// Ajan 0 — dondurulmuş sözleşme. Uygulayan: Ajan 1 (core/engine/game_controller.dart).
import '../models/models.dart';

/// GameState'i değiştirmenin TEK yolu. Her çağrı durumu günceller ve
/// otomatik kaydı tetikler. Oyun saati (tick) motorun içindedir; modüller
/// tick çağırmaz.
///
/// Motorun tick içinde kendiliğinden yaptıkları:
/// - aktif işleri autoDigRate ile ilerletir, elapsedSec'i artırır
/// - dugM3 >= volumeM3 olunca işi [JobStatus.finished] yapar
/// - bot firmaları büyütür, şirket seviyesini ve açılan bölgeleri günceller
/// - playTimeSec'i artırır, periyodik kaydeder
abstract interface class GameActions {
  // ── İhale (Ajan 2) ──────────────────────────────────────────────

  /// Panoyu verilen listeyle değiştirir (eksilen ihaleleri tamamlamak için).
  void setTenderBoard(List<Tender> board);

  /// Kayıtla çakışmayan yeni kimlik: '${prefix}_$n'.
  String newId(String prefix);

  /// İhale kazanıldı ya da davetli iş kabul edildi. Economy.pickVehiclesFor ile
  /// araçları atar, ihaleyi panodan siler, stats.tendersWon'u artırır (davetli hariç).
  /// Dönüş: yeni Job id. Economy.canTake false ise null döner, durum değişmez.
  String? startJob(Tender tender, int contractPrice);

  /// İhale kaybedildi: panodan siler, stats.tendersLost'u artırır.
  void recordTenderLost(String tenderId);

  // ── Şantiye (Ajan 3) ────────────────────────────────────────────

  /// Dokun-kaz: tapBucketM3 × [combo] kadar kazar, stats.tapDigs++.
  /// Dönüş: gerçekten kazılan m³ (kalan hacimle sınırlı).
  double tapDig(String jobId, int combo);

  /// Altın kova / hurda / dolgu satışı gibi anlık nakit: kasaya ekler,
  /// job.bonusCash'e yazar.
  void addJobBonusCash(String jobId, int amount);

  /// En iyi komboyu kaydeder (stats.bestCombo = max).
  void recordCombo(int combo);

  /// Şans kartı alanlarını değiştirir: volumeM3, contractPrice, paymentMult,
  /// rushDeadlineSec, slowUntilSec, slowMult, chanceCardShown. Diğer alanlara
  /// dokunan güncelleme motor tarafından yok sayılır.
  void modifyJob(String jobId, Job Function(Job job) update);

  /// Bitmiş işin hakedişini kasaya yatırır, araçları serbest bırakır, işi paid yapar,
  /// leasing kesintisini uygular. [multiplier] ödüllü reklam 2 katı içindir;
  /// yalnızca pozitif net'e uygulanır. Dönüş: uygulanan döküm.
  PaymentBreakdown collectPayment(String jobId, {int multiplier = 1});

  // ── Arayüz (Ajan 5) ─────────────────────────────────────────────

  void setTutorialStep(int step, {bool done = false});
  void updateSettings(GameSettings settings);

  // ── Gelir / bağlılık (Ajan 6, Aşama 3) ──────────────────────────

  void addCash(int amount);
  void setRemoveAds(bool value);
  void resetInterstitialCounter();

  // ── Yaşam döngüsü ───────────────────────────────────────────────

  /// Bekletmeden kaydeder (uygulama arka plana geçerken).
  Future<void> flush();

  /// Kaydı siler, yeni oyun başlatır (Şirket → Ayarlar).
  Future<void> resetGame();
}
