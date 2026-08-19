import 'dart:async';
import 'dart:typed_data';

import 'package:nfc_manager/nfc_manager.dart';

/// يقرأ UID الفريد المطبوع على شريحة أي بطاقة RFID/NFC (Mifare Classic،
/// NTAG21x، ISO14443، إلخ) — يشتغل مع كل الأنواع تقريباً لأنه UID جزء
/// أساسي من بروتوكول NFC نفسه، بغض النظر عن نوع الشريحة أو دعمها للكتابة.
class NfcService {
  NfcService._();

  /// يبدأ جلسة مسح ويرجع UID كـ hex string (مثال: "04A3B2C1").
  /// يرمي Exception لو NFC غير مدعوم بالجهاز أو المستخدم ألغى العملية.
  static Future<String> scanCardUid({
    Duration timeout = const Duration(seconds: 20),
  }) async {
    final isAvailable = await NfcManager.instance.isAvailable();
    if (!isAvailable) {
      throw Exception(
        'NFC غير مفعّل أو غير مدعوم بهذا الجهاز. فعّله من إعدادات الهاتف.',
      );
    }

    final completer = _NfcCompleter();

    await NfcManager.instance.startSession(
      onDiscovered: (NfcTag tag) async {
        try {
          final uid = _extractUid(tag);
          if (uid == null) {
            completer.completeError(
              Exception('تعذّر قراءة UID من هذه البطاقة. جرّب بطاقة أخرى.'),
            );
          } else {
            completer.complete(uid);
          }
        } finally {
          await NfcManager.instance.stopSession();
        }
      },
      onError: (error) async {
        completer.completeError(Exception(error.message));
      },
    );

    return completer.future.timeout(
      timeout,
      onTimeout: () {
        NfcManager.instance.stopSession();
        throw Exception(
          'انتهت مهلة المسح — قرّب البطاقة من الهاتف وحاول مجدداً',
        );
      },
    );
  }

  /// يحاول استخراج الـ identifier من أي نوع تقنية NFC معروفة —
  /// كل نوع بطاقة (Mifare/NTAG/ISO14443/...) بيخزّن identifier بمفتاح مختلف
  /// بالـ map يلي بترجعه nfc_manager، فبنجرب كل الاحتمالات الشائعة.
  static String? _extractUid(NfcTag tag) {
    final data = tag.data as Map;
    const possibleKeys = [
      'nfca',
      'nfcb',
      'nfcf',
      'nfcv',
      'mifareclassic',
      'mifareultralight',
      'isodep',
      'felica',
    ];

    for (final key in possibleKeys) {
      final tech = data[key];
      if (tech is Map && tech['identifier'] != null) {
        final identifier = tech['identifier'];
        if (identifier is Uint8List || identifier is List<int>) {
          return _bytesToHex(identifier as List<int>);
        }
      }
    }
    return null;
  }

  static String _bytesToHex(List<int> bytes) {
    return bytes
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join()
        .toUpperCase();
  }
}

/// Completer بسيط لتحويل callback-based API لـ Future — لأن NfcManager
/// بيستخدم onDiscovered callback مش Future مباشرة.
class _NfcCompleter {
  final _completer = Completer<String>();
  bool _isCompleted = false;

  Future<String> get future => _completer.future;

  void complete(String value) {
    if (!_isCompleted) {
      _isCompleted = true;
      _completer.complete(value);
    }
  }

  void completeError(Object error) {
    if (!_isCompleted) {
      _isCompleted = true;
      _completer.completeError(error);
    }
  }
}
