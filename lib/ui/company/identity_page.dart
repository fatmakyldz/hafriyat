// Ajan 5 — firma kimliği ekranı (Bölüm 14.2): ad, hazır logo, zemin rengi, önizleme.
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../kit/kit.dart';

/// Kimlik ekranını kabuğun üstüne tam ekran açar.
Future<void> openIdentityPage(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const IdentityPage()));

class IdentityPage extends ConsumerStatefulWidget {
  const IdentityPage({super.key});

  @override
  ConsumerState<IdentityPage> createState() => _IdentityPageState();
}

class _IdentityPageState extends ConsumerState<IdentityPage> {
  late final TextEditingController _name;
  late int _logoId;
  late int _colorIndex;

  @override
  void initState() {
    super.initState();
    final identity = ref.read(gameStateProvider).identity;
    _name = TextEditingController(text: identity.name ?? '');
    _logoId = identity.logoId.clamp(0, companyLogoCount - 1);
    _colorIndex = identity.colorIndex.clamp(
      0,
      AppColors.logoPalette.length - 1,
    );
    _name.addListener(_changed);
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _name.removeListener(_changed);
    _name.dispose();
    super.dispose();
  }

  CompanyIdentity get _draft {
    final text = _name.text.trim();
    return ref
        .read(gameStateProvider)
        .identity
        .copyWith(
          name: () => text.isEmpty ? null : text,
          logoId: _logoId,
          colorIndex: _colorIndex,
          asked: true,
        );
  }

  void _save() {
    ref.read(gameActionsProvider).setIdentity(_draft);
    Navigator.of(context).maybePop();
  }

  void _pick(VoidCallback change) {
    ref.read(feedbackProvider).buttonTap();
    setState(change);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final draft = _draft;
    return FullScreenLayout(
      main: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ScreenHeader(
            title: l.uiIdentityTitle,
            trailing: const CloseIconButton(),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.gapLarge,
                AppSizes.gapMedium,
                AppSizes.gapLarge,
                AppSizes.gapLarge,
              ),
              children: [
                SectionLabel(l.uiIdentityName),
                TextField(
                  controller: _name,
                  // Döndürülmüş web önizlemede sistem klavyesi dik açılır; oyun içi klavye.
                  readOnly: RotatedViewScope.of(context),
                  showCursor: true,
                  onTap: RotatedViewScope.of(context)
                      ? () => showGameKeyboard(
                          context,
                          controller: _name,
                          maxLength: AppSizes.companyNameMaxLength,
                          hint: l.uiIdentityNameHint(l.corePlayerCompany),
                        )
                      : null,
                  maxLength: AppSizes.companyNameMaxLength,
                  maxLengthEnforcement: MaxLengthEnforcement.enforced,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(
                      AppSizes.companyNameMaxLength,
                    ),
                  ],
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  style: bodyStyle(AppSizes.bodyText),
                  cursorColor: AppColors.yellow,
                  decoration: InputDecoration(
                    isDense: true,
                    filled: true,
                    fillColor: AppColors.card,
                    hintText: l.uiIdentityNameHint(l.corePlayerCompany),
                    hintStyle: bodyStyle(
                      AppSizes.bodyText,
                      color: AppColors.steel,
                    ),
                    counterStyle: bodyStyle(
                      AppSizes.captionText,
                      color: AppColors.steel,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        AppSizes.buttonRadius,
                      ),
                      borderSide: const BorderSide(color: AppColors.divider),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        AppSizes.buttonRadius,
                      ),
                      borderSide: const BorderSide(color: AppColors.divider),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        AppSizes.buttonRadius,
                      ),
                      borderSide: const BorderSide(
                        color: AppColors.yellow,
                        width: AppSizes.cardBorderSelected,
                      ),
                    ),
                  ),
                ),
                SectionLabel(l.uiIdentityLogo),
                Wrap(
                  spacing: AppSizes.gap,
                  runSpacing: AppSizes.gap,
                  children: [
                    for (var i = 0; i < companyLogoCount; i++)
                      _Choice(
                        selected: i == _logoId,
                        label: l.uiIdentityLogoOption(i + 1),
                        onTap: () => _pick(() => _logoId = i),
                        child: CompanyLogo(
                          logoId: i,
                          colorIndex: _colorIndex,
                          size: AppSizes.logoGridCell,
                        ),
                      ),
                  ],
                ),
                SectionLabel(l.uiIdentityColor),
                Wrap(
                  spacing: AppSizes.gap,
                  runSpacing: AppSizes.gap,
                  children: [
                    for (var i = 0; i < AppColors.logoPalette.length; i++)
                      _Choice(
                        selected: i == _colorIndex,
                        label: l.uiIdentityColorOption(i + 1),
                        circle: true,
                        onTap: () => _pick(() => _colorIndex = i),
                        child: Container(
                          width: AppSizes.colorSwatch,
                          height: AppSizes.colorSwatch,
                          decoration: BoxDecoration(
                            color: AppColors.logoPalette[i],
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      panel: SidePanel(
        title: l.uiIdentityPreview,
        action: PrimaryButton(
          label: l.uiIdentitySave,
          icon: Icons.check_rounded,
          expand: true,
          feedback: true,
          onPressed: _save,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSizes.gap),
            Center(child: CompanyLogo.of(draft, size: AppSizes.logoPreview)),
            const SizedBox(height: AppSizes.gapMedium),
            Text(
              companyDisplayName(l, draft),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: displayStyle(AppSizes.titleText),
            ),
            const SizedBox(height: AppSizes.gapMedium),
            // Sıralamadaki görünüm.
            Container(
              height: AppSizes.rankRowHeight,
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.gap),
              decoration: BoxDecoration(
                color: AppColors.yellow,
                borderRadius: BorderRadius.circular(AppSizes.gap),
              ),
              child: Row(
                children: [
                  CompanyLogo.of(draft, size: AppSizes.logoRank),
                  const SizedBox(width: AppSizes.gap),
                  Expanded(
                    child: Text(
                      companyDisplayName(l, draft),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: bodyStyle(
                        AppSizes.smallText,
                        color: AppColors.asphalt,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Seçilebilir logo / renk kutusu (dokunma alanı ≥ 44 pt).
class _Choice extends StatelessWidget {
  const _Choice({
    required this.selected,
    required this.label,
    required this.onTap,
    required this.child,
    this.circle = false,
  });

  final bool selected;
  final String label;
  final VoidCallback onTap;
  final Widget child;
  final bool circle;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppDurations.pressDown,
        constraints: const BoxConstraints(
          minWidth: AppSizes.minTouch,
          minHeight: AppSizes.minTouch,
        ),
        padding: const EdgeInsets.all(AppSizes.gapTiny),
        decoration: BoxDecoration(
          shape: circle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: circle
              ? null
              : BorderRadius.circular(AppSizes.buttonRadius),
          border: Border.all(
            color: selected ? AppColors.yellow : Colors.transparent,
            width: AppSizes.cardBorderSelected,
          ),
        ),
        child: child,
      ),
    ),
  );
}
