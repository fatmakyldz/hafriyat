// Ajan 5 — gerçek cihazda mı (iOS/Android)? Masaüstü ve test ortamında false.
import 'dart:io' show Platform;

bool get nativeSoundPlatform => Platform.isIOS || Platform.isAndroid;
