// Ajan 0 — dondurulmuş sözleşme (Aşama 2 eki). Uygulayan: Ajan 6.

/// Yerel bildirim: yalnızca "işin bitti" ve "çarkın hazır", günde en fazla 2 (Bölüm 9, Ajan 6).
abstract interface class NotificationService {
  Future<void> init();

  /// İzin ister (iOS). İlk kez anlamlı bir anda çağrılır (ör. ilk iş bitince).
  Future<bool> requestPermission();

  /// Uygulama arka plana geçerken çağrılır: önceki planı silip yenisini kurar.
  /// [jobDoneIn]: en erken bitecek işin kalan süresi (yoksa null).
  /// [wheelReadyIn]: bedava çarkın açılmasına kalan süre (yoksa null).
  Future<void> reschedule({Duration? jobDoneIn, Duration? wheelReadyIn});

  Future<void> cancelAll();
}

class NoopNotificationService implements NotificationService {
  const NoopNotificationService();
  @override
  Future<void> init() async {}
  @override
  Future<bool> requestPermission() async => false;
  @override
  Future<void> reschedule({
    Duration? jobDoneIn,
    Duration? wheelReadyIn,
  }) async {}
  @override
  Future<void> cancelAll() async {}
}
