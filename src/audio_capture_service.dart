/// Platform-specific audio recording adapter implemented by the Flutter host.
///
/// Implementations should handle microphone permissions, app lifecycle, secure
/// file storage, and cleanup according to the approved field protocol.
abstract class AudioRecorderAdapter {
  Future<void> start();
  Future<String> stop();
}

/// Consent-gated boundary around a platform audio recorder.
///
/// This service does not obtain consent itself or persist metadata. The host UI
/// must explain recording and obtain explicit consent before calling [start].
class AudioCaptureService {
  AudioCaptureService(this._recorder);

  final AudioRecorderAdapter _recorder;
  bool _isRecording = false;

  bool get isRecording => _isRecording;

  Future<void> start({required bool recordingConsentGranted}) async {
    if (!recordingConsentGranted) {
      throw StateError('Recording cannot start without explicit consent.');
    }
    if (_isRecording) {
      throw StateError('Recording is already in progress.');
    }

    await _recorder.start();
    _isRecording = true;
  }

  Future<String> stop() async {
    if (!_isRecording) {
      throw StateError('No recording is in progress.');
    }

    final path = await _recorder.stop();
    _isRecording = false;
    return path;
  }
}
