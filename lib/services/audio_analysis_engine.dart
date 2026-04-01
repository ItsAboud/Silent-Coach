import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:record/record.dart';

/// تحليل الصوت: قمّة الإطار + RMS + استطلاع مستوى dB من المسجّل.
/// عتبات مضبوطة لميكروفون الهاتف (ليست استوديو).
class AudioAnalysisEngine {
  AudioRecorder? _recorder;
  StreamSubscription<Uint8List>? _sub;
  Timer? _amplitudePoll;
  final List<int> _byteBuffer = [];

  static const int _sampleRate = 16000;
  static const int _bytesPerSample = 2;
  /// ~١٠٠ms — استجابة أسرع لرفع الصوت.
  static const int _samplesPerFrame = 1600;

  Future<void> start(
    void Function(String message, IconData icon, String dedupeKey) emit, {
    void Function(Object error)? onStreamError,
  }) async {
    await stop();

    AudioRecorder? recorder;
    try {
      recorder = AudioRecorder();
      final allowed = await recorder.hasPermission();
      if (!allowed) {
        await recorder.dispose();
        recorder = null;
        throw Exception('Microphone permission denied');
      }

      final stream = await recorder.startStream(
        RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: _sampleRate,
          numChannels: 1,
          noiseSuppress: true,
          echoCancel: true,
        ),
      );
      _recorder = recorder;
      recorder = null;

      final rmsWindow = <double>[];
      var lastLoud = DateTime.fromMillisecondsSinceEpoch(0);
      var lastFast = DateTime.fromMillisecondsSinceEpoch(0);

      /// dBFS: القيم أقرب لـ 0 تعني صوتًا أعلى (0 = أقصى نظري).
      void tryEmitLoud(DateTime now) {
        if (now.difference(lastLoud) < const Duration(seconds: 10)) {
          return;
        }
        lastLoud = now;
        emit('خفّف من نبرة صوتك قليلًا', Icons.volume_down_rounded, 'loud');
      }

      _amplitudePoll = Timer.periodic(const Duration(milliseconds: 350), (_) async {
        final rec = _recorder;
        if (rec == null) {
          return;
        }
        try {
          final amp = await rec.getAmplitude();
          final now = DateTime.now();
          if (amp.max > -13.5 || amp.current > -16.0) {
            tryEmitLoud(now);
          }
        } catch (_) {}
      });

      _sub = stream.listen(
        (chunk) {
          _byteBuffer.addAll(chunk);
          final need = _samplesPerFrame * _bytesPerSample;
          while (_byteBuffer.length >= need) {
            final frame = Uint8List.fromList(_byteBuffer.sublist(0, need));
            _byteBuffer.removeRange(0, need);
            final samples = frame.buffer.asInt16List(
              frame.offsetInBytes ~/ 2,
              frame.lengthInBytes ~/ 2,
            );
            var sumSq = 0.0;
            var peak = 0.0;
            for (var i = 0; i < samples.length; i++) {
              final v = samples[i] / 32768.0;
              final a = v.abs();
              if (a > peak) {
                peak = a;
              }
              sumSq += v * v;
            }
            final rms = sqrt(sumSq / max(1, samples.length));
            final now = DateTime.now();

            rmsWindow.add(rms);
            if (rmsWindow.length > 24) {
              rmsWindow.removeAt(0);
            }

            final loudByPcm =
                peak >= 0.13 || rms >= 0.065;
            if (loudByPcm) {
              tryEmitLoud(now);
            }

            if (rmsWindow.length >= 12) {
              final mean = rmsWindow.reduce((a, b) => a + b) / rmsWindow.length;
              if (mean > 0.018 && mean < 0.42) {
                var varSum = 0.0;
                for (final r in rmsWindow) {
                  varSum += (r - mean) * (r - mean);
                }
                final std = sqrt(varSum / rmsWindow.length);
                if (std / (mean + 1e-6) > 1.05 &&
                    now.difference(lastFast) > const Duration(seconds: 22)) {
                  emit(
                    'أنت تتكلم بسرعة كبيرة — حاول إبطاء الإيقاع قليلًا',
                    Icons.record_voice_over_outlined,
                    'fast',
                  );
                  lastFast = now;
                }
              }
            }
          }
        },
        onError: (Object e, StackTrace st) => onStreamError?.call(e),
      );
    } catch (e) {
      if (recorder != null) {
        await recorder.dispose();
      }
      onStreamError?.call(e);
      rethrow;
    }
  }

  Future<void> stop() async {
    _amplitudePoll?.cancel();
    _amplitudePoll = null;
    await _sub?.cancel();
    _sub = null;
    _byteBuffer.clear();
    final r = _recorder;
    _recorder = null;
    if (r != null) {
      try {
        await r.stop();
      } catch (_) {}
      await r.dispose();
    }
  }
}
