#!/usr/bin/env bash
# Ajan 0 — tek komutluk denetim: l10n üretimi, analiz, testler, gömülü metin/sayı taraması,
# (macOS'ta) iOS derlemesi. Ajan 7 yalnızca bu çıktıyı okur.
#
# Kullanım: tool/check.sh            (tümü)
#           tool/check.sh --quick    (iOS derlemesini atla)
set -uo pipefail
cd "$(dirname "$0")/.."
quiet() { grep -v -E "Woah! You appear|superuser privileges|^  /$|📎" || true; }

fail=0
step() { printf '\n== %s ==\n' "$1"; }
result() { if [ "$1" -eq 0 ]; then echo "SONUÇ: GEÇTİ"; else echo "SONUÇ: KALDI"; fail=1; fi; }

step "1/5 l10n (ARB birleştir + üret)"
./tool/l10n.sh 2>&1 | quiet; result "${PIPESTATUS[0]}"

step "2/5 flutter analyze"
flutter analyze --no-fatal-infos 2>&1 | quiet | tail -40; result "${PIPESTATUS[0]}"

step "3/5 flutter test"
flutter test 2>&1 | quiet | tail -25; result "${PIPESTATUS[0]}"

step "4/5 gömülü metin / sayı taraması"
python3 tool/scan_hardcoded.py; result $?

step "5/5 iOS derlemesi"
if [ "${1:-}" = "--quick" ]; then
  echo "atlandı (--quick)"
elif [ "$(uname)" = "Darwin" ]; then
  flutter build ios --release --no-codesign 2>&1 | quiet | tail -15; result "${PIPESTATUS[0]}"
else
  echo "atlandı: iOS derlemesi yalnızca macOS + Xcode'da yapılır (Linux'ta 3. adımdaki derleme testi Dart kodunun tamamını derler)"
fi

echo
if [ $fail -eq 0 ]; then echo "CHECK: YEŞİL"; else echo "CHECK: KIRMIZI"; fi
exit $fail
