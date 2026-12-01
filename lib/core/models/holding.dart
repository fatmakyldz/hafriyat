// Ajan 0 — dondurulmuş sözleşme (Aşama 5 eki). Firma kimliği ve holding (prestij).

/// Oyuncunun firma kimliği. [name] null ise ARB'deki varsayılan ad gösterilir.
class CompanyIdentity {
  const CompanyIdentity({
    this.name,
    this.logoId = 0,
    this.colorIndex = 0,
    this.asked = false,
  });

  final String? name;

  /// `assets/sprites/logo_<logoId>.png` (Ajan 5 üretir).
  final int logoId;

  /// Logo zemin rengi; palet ui tokens'tadır (Ajan 5).
  final int colorIndex;

  /// İlk hakedişten sonraki kimlik sorusu soruldu mu.
  final bool asked;

  CompanyIdentity copyWith({
    String? Function()? name,
    int? logoId,
    int? colorIndex,
    bool? asked,
  }) => CompanyIdentity(
    name: name != null ? name() : this.name,
    logoId: logoId ?? this.logoId,
    colorIndex: colorIndex ?? this.colorIndex,
    asked: asked ?? this.asked,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'logoId': logoId,
    'colorIndex': colorIndex,
    'asked': asked,
  };

  factory CompanyIdentity.fromJson(Map<String, dynamic> j) => CompanyIdentity(
    name: j['name'] as String?,
    logoId: (j['logoId'] as int?) ?? 0,
    colorIndex: (j['colorIndex'] as int?) ?? 0,
    asked: (j['asked'] as bool?) ?? false,
  );
}

/// Holding yatırımları (kalıcı, devirden etkilenmez). Adlar balance.json → perks anahtarlarıdır.
enum HoldingPerk {
  digSpeed,
  haulSpeed,
  tenderEdge,
  startCash,
  offlineCap,
  passiveIncome,
  managerDiscount,
  goldenChance,
}

/// Holding durumu: devirden etkilenmeyen her şey.
class HoldingState {
  const HoldingState({
    this.resets = 0,
    this.reputation = 0,
    this.reputationEarned = 0,
    this.perks = const {},
    this.runDugM3 = 0,
  });

  /// Kaç kez devredildi.
  final int resets;

  /// Harcanabilir İtibar.
  final int reputation;

  /// Toplam kazanılan İtibar (liderlik tablosu).
  final int reputationEarned;

  /// Yatırım seviyeleri (0..perks.maxLevel).
  final Map<HoldingPerk, int> perks;

  /// Bu dönemde (son devirden beri) kazılan hacim — İtibar bununla hesaplanır.
  final double runDugM3;

  int perk(HoldingPerk p) => perks[p] ?? 0;

  HoldingState copyWith({
    int? resets,
    int? reputation,
    int? reputationEarned,
    Map<HoldingPerk, int>? perks,
    double? runDugM3,
  }) => HoldingState(
    resets: resets ?? this.resets,
    reputation: reputation ?? this.reputation,
    reputationEarned: reputationEarned ?? this.reputationEarned,
    perks: perks ?? this.perks,
    runDugM3: runDugM3 ?? this.runDugM3,
  );

  Map<String, dynamic> toJson() => {
    'resets': resets,
    'reputation': reputation,
    'reputationEarned': reputationEarned,
    'perks': {for (final e in perks.entries) e.key.name: e.value},
    'runDugM3': runDugM3,
  };

  factory HoldingState.fromJson(Map<String, dynamic> j) => HoldingState(
    resets: (j['resets'] as int?) ?? 0,
    reputation: (j['reputation'] as int?) ?? 0,
    reputationEarned: (j['reputationEarned'] as int?) ?? 0,
    perks: {
      for (final e in ((j['perks'] as Map?) ?? const {}).entries)
        HoldingPerk.values.byName(e.key as String): e.value as int,
    },
    runDugM3: (j['runDugM3'] as num?)?.toDouble() ?? 0,
  );
}
