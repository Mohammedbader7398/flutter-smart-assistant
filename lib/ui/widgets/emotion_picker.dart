import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/emotion/emotion_service.dart';

class EmotionPicker {
  static final _picker = ImagePicker();

  static Future<EmotionResult?> pickAndAnalyze(
    BuildContext context, {
    required bool preferCamera,
  }) async {
    // 1) حاول كاميرا
    if (preferCamera) {
      final cam = await _pick(ImageSource.camera);
      if (cam != null) {
        return _analyze(cam);
      }
    }

    // 2) ثم معرض
    final gal = await _pick(ImageSource.gallery);
    if (gal != null) {
      return _analyze(gal);
    }

    // 3) المستخدم ألغى الاثنين
    return null;
  }

  static Future<XFile?> _pick(ImageSource source) async {
    try {
      return await _picker.pickImage(source: source, imageQuality: 90);
    } catch (_) {
      return null;
    }
  }

  static Future<EmotionResult> _analyze(XFile file) async {
    final bytes = await File(file.path).readAsBytes();
    return EmotionService.instance.predictFromBytes(bytes);
  }
}
