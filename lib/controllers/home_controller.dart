import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../core/constants.dart';
import '../l10n/app_strings.dart';
import '../models/synth_status.dart';
import '../models/tts_request.dart';
import '../models/voice_option.dart';
import '../services/audio_controller.dart';
import '../services/edge_tts_repository.dart';
import '../services/file_service.dart';
import '../services/preferences_service.dart';
import '../utils/language_detector.dart';

class HomeController extends ChangeNotifier {
  HomeController({
    required this.preferences,
    EdgeTtsRepository? repository,
    AudioController? audioController,
    FileService? fileService,
  })  : _repository = repository ?? EdgeTtsRepository(preferences),
        _audio = audioController ?? AudioController(),
        _fileService = fileService ?? FileService();

  final PreferencesService preferences;
  final EdgeTtsRepository _repository;
  final AudioController _audio;
  final FileService _fileService;

  final TextEditingController textController = TextEditingController();

  String uiLanguage = AppConstants.defaultUiLanguage;
  List<VoiceOption> _allVoices = <VoiceOption>[];
  String? _language;
  String _gender = AppConstants.defaultGender;
  String? _selectedVoice;
  int _rate = AppConstants.defaultRate;
  int _volume = AppConstants.defaultVolume;
  int _pitch = AppConstants.defaultPitch;

  SynthState _state = const SynthState();
  Uint8List? _audioBytes;
  String? _savedPath;
  bool _cancelRequested = false;
  Timer? _detectTimer;
  DateTime? _manualLanguageAt;
  StreamSubscription<PlayerState>? _playerSubscription;

  void Function(String message, {bool isError})? onMessage;

  AppStrings get strings => AppStrings(uiLanguage == 'zh');
  List<VoiceOption> get allVoices => List.unmodifiable(_allVoices);
  String? get language => _language;
  String get gender => _gender;
  String? get selectedVoice => _selectedVoice;
  int get rate => _rate;
  int get volume => _volume;
  int get pitch => _pitch;
  SynthState get state => _state;
  Stream<Duration> get positionStream => _audio.positionStream;
  Stream<Duration?> get durationStream => _audio.durationStream;
  Uint8List? get audioBytes => _audioBytes;
  String? get savedPath => _savedPath;
  bool get hasAudio => _audioBytes != null;

  List<String> get languages {
    final set = <String>{for (final voice in _allVoices) voice.language};
    final list = set.toList();
    final priority = AppConstants.languagePriority;
    list.sort((a, b) {
      final ia = priority.indexOf(a);
      final ib = priority.indexOf(b);
      if (ia == -1 && ib == -1) return a.compareTo(b);
      if (ia == -1) return 1;
      if (ib == -1) return -1;
      return ia.compareTo(ib);
    });
    return list;
  }

  List<VoiceOption> get filteredVoices {
    final list = _allVoices.where((voice) {
      final okLanguage = _language == null || voice.language == _language;
      final okGender = _gender == AppConstants.defaultGender || voice.gender == _gender;
      return okLanguage && okGender;
    }).toList();
    list.sort((a, b) => a.shortName.compareTo(b.shortName));
    return list;
  }

  bool get canGenerate =>
      textController.text.trim().isNotEmpty &&
      _selectedVoice != null &&
      !_state.isBusy;

  Future<void> initialize() async {
    uiLanguage = preferences.uiLanguage;
    _language = preferences.language;
    _gender = preferences.gender ?? AppConstants.defaultGender;
    _rate = preferences.rate;
    _volume = preferences.volume;
    _pitch = preferences.pitch;
    _selectedVoice = preferences.voice;
    textController.text = '';

    _playerSubscription = _audio.stateStream.listen(_handlePlayerState);
    _state = _state.copyWith(
      phase: SynthPhase.loadingVoices,
      clearError: true,
      message: strings.statusLoadingVoices,
    );
    notifyListeners();

    try {
      _allVoices = await _repository.loadVoices();
      _ensureVoiceSelection();
      _state = _state.copyWith(
        phase: SynthPhase.idle,
        clearError: true,
        progress: 0,
        message: strings.statusIdle,
      );
    } on Object catch (_) {
      _state = _state.copyWith(
        phase: SynthPhase.error,
        progress: 0,
        error: strings.errorNetwork,
      );
    }
    notifyListeners();
    unawaited(_refreshVoices());
  }

  Future<void> _refreshVoices() async {
    try {
      final voices = await _repository.refreshVoices();
      _allVoices = voices;
      _ensureVoiceSelection();
      notifyListeners();
    } on Object {
      _notify(strings.voicesFallback, isError: false);
    }
  }

  void _handlePlayerState(PlayerState playerState) {
    if (_state.isBusy || _state.hasError) return;
    SynthPhase nextPhase;
    if (playerState.playing) {
      nextPhase = SynthPhase.playing;
    } else if (playerState.processingState == ProcessingState.completed) {
      // 播放结束后回到起点, 让进度条与按钮都恢复到可重新试听状态。
      unawaited(_audio.seek(Duration.zero));
      _state = _state.copyWith(
        phase: SynthPhase.stopped,
        progress: 0,
        clearError: true,
        message: strings.statusStopped,
      );
      notifyListeners();
      return;
    } else if (_state.phase == SynthPhase.playing) {
      nextPhase = SynthPhase.paused;
    } else {
      return;
    }
    _state = _state.copyWith(
      phase: nextPhase,
      message: nextPhase == SynthPhase.playing
          ? strings.statusPlaying
          : (nextPhase == SynthPhase.paused
              ? strings.statusPaused
              : strings.statusStopped),
    );
    notifyListeners();
  }

  void setUiLanguage(String value) {
    if (value != 'zh' && value != 'en') return;
    uiLanguage = value;
    unawaited(preferences.setString(AppConstants.prefUiLanguage, value));
    _state = _state.copyWith(
      message: _defaultStatusMessage(),
      clearError: _state.phase != SynthPhase.error,
    );
    notifyListeners();
  }

  void setLanguage(String? value) {
    _language = value;
    _manualLanguageAt = DateTime.now();
    unawaited(preferences.setString(AppConstants.prefLanguage, value ?? ''));
    _ensureVoiceSelection();
    notifyListeners();
  }

  void setGender(String value) {
    _gender = value;
    unawaited(preferences.setString(AppConstants.prefGender, value));
    _ensureVoiceSelection();
    notifyListeners();
  }

  void setVoice(String value) {
    _selectedVoice = value;
    unawaited(preferences.setString(AppConstants.prefVoice, value));
    notifyListeners();
  }

  void setRate(int value) {
    _rate = value;
    unawaited(preferences.setInt(AppConstants.prefRate, value));
    notifyListeners();
  }

  void setVolume(int value) {
    _volume = value;
    unawaited(preferences.setInt(AppConstants.prefVolume, value));
    notifyListeners();
  }

  void setPitch(int value) {
    _pitch = value;
    unawaited(preferences.setInt(AppConstants.prefPitch, value));
    notifyListeners();
  }

  void resetParameters() {
    setRate(AppConstants.defaultRate);
    setVolume(AppConstants.defaultVolume);
    setPitch(AppConstants.defaultPitch);
  }

  void clearText() {
    textController.clear();
    _detectTimer?.cancel();
    _state = _state.copyWith(
      phase: SynthPhase.idle,
      progress: 0,
      clearError: true,
      message: strings.statusIdle,
    );
    notifyListeners();
  }

  void onTextChanged(String _) {
    notifyListeners();
    _detectTimer?.cancel();
    _detectTimer = Timer(const Duration(milliseconds: 800), _autoDetectLanguage);
  }

  void _autoDetectLanguage() {
    if (_state.isBusy) return;
    final detected = LanguageDetector.detect(textController.text);
    if (detected == null) return;
    final lastManual = _manualLanguageAt;
    if (lastManual != null &&
        DateTime.now().difference(lastManual) < const Duration(seconds: 8)) {
      return;
    }
    if (!languages.contains(detected) || detected == _language) return;
    _language = detected;
    unawaited(preferences.setString(AppConstants.prefLanguage, detected));
    _ensureVoiceSelection();
    notifyListeners();
  }

  void _ensureVoiceSelection() {
    final voices = filteredVoices;
    if (voices.isEmpty) {
      _selectedVoice = null;
      return;
    }
    if (_selectedVoice == null ||
        !voices.any((voice) => voice.shortName == _selectedVoice)) {
      _selectedVoice = voices.first.shortName;
    }
  }

  String _defaultStatusMessage() {
    switch (_state.phase) {
      case SynthPhase.idle:
        return strings.statusIdle;
      case SynthPhase.loadingVoices:
        return strings.statusLoadingVoices;
      case SynthPhase.preparing:
        return strings.statusPreparing;
      case SynthPhase.synthesizing:
        return strings.statusSynthesizing;
      case SynthPhase.playing:
        return strings.statusPlaying;
      case SynthPhase.paused:
        return strings.statusPaused;
      case SynthPhase.stopped:
        return strings.statusStopped;
      case SynthPhase.error:
        return strings.statusError;
    }
  }

  Future<void> generate() async {
    final text = textController.text.trim();
    if (text.isEmpty) {
      _notify(strings.errorEmptyText, isError: true);
      return;
    }
    if (text.length > AppConstants.maxTextLength) {
      _notify(strings.errorTextTooLong, isError: true);
      return;
    }
    final voice = _selectedVoice;
    if (voice == null || voice.isEmpty) {
      _notify(strings.errorNoVoice, isError: true);
      return;
    }
    if (_state.isBusy) return;

    _cancelRequested = false;
    await _audio.stop();
    final request = TtsRequest(
      text: text,
      voice: voice,
      rate: _rate,
      volume: _volume,
      pitch: _pitch,
    );

    _state = _state.copyWith(
      phase: SynthPhase.preparing,
      progress: 0,
      clearError: true,
      clearMessage: true,
    );
    notifyListeners();

    try {
      final bytes = await _repository.synthesize(
        request,
        onProgress: (progress) {
          if (_cancelRequested) return;
          _state = _state.copyWith(
            phase: SynthPhase.synthesizing,
            progress: progress,
          );
          notifyListeners();
        },
        shouldCancel: () => _cancelRequested,
      );
      if (_cancelRequested) throw const SynthesisCanceledException();

      _audioBytes = bytes;
      _savedPath = null;
      _state = _state.copyWith(
        phase: SynthPhase.playing,
        progress: 1,
        clearError: true,
        message: strings.statusPlaying,
      );
      notifyListeners();
      await _audio.playBytes(bytes);
      _notify(strings.successGenerated);
    } on Object catch (error) {
      if (_cancelRequested) {
        _state = _state.copyWith(
          phase: SynthPhase.stopped,
          progress: 0,
          clearError: true,
          message: strings.statusStopped,
        );
        notifyListeners();
        return;
      }
      final message = _mapError(error);
      _state = _state.copyWith(
        phase: SynthPhase.error,
        progress: 0,
        error: message,
      );
      notifyListeners();
      _notify(message, isError: true);
    }
  }

  void stop() {
    _cancelRequested = true;
    unawaited(_audio.stop());
    _state = _state.copyWith(
      phase: SynthPhase.stopped,
      progress: 0,
      clearError: true,
      message: strings.statusStopped,
    );
    notifyListeners();
  }

  Future<void> seek(Duration position) => _audio.seek(position);

  Future<void> togglePlayback() async {
    final bytes = _audioBytes;
    if (bytes == null) {
      _notify(strings.errorNoAudio, isError: true);
      return;
    }
    if (_audio.isPlaying) {
      await _audio.pause();
      return;
    }
    if (_state.phase == SynthPhase.stopped) {
      await _audio.playFromStart();
      _state = _state.copyWith(
        phase: SynthPhase.playing,
        progress: 0,
        clearError: true,
        message: strings.statusPlaying,
      );
      notifyListeners();
      return;
    }
    await _audio.play();
  }

  Future<void> saveAudio() async {
    final bytes = _audioBytes;
    if (bytes == null) {
      _notify(strings.errorNoAudio, isError: true);
      return;
    }
    try {
      final pickedPath = await _fileService.pickDesktopSavePath();
      late final String path;
      if (pickedPath != null) {
        await _fileService.saveToPath(bytes, pickedPath);
        path = pickedPath;
      } else {
        path = await _fileService.saveMp3(bytes);
      }
      _savedPath = path;
      _notify('${strings.saved}: $path');
      notifyListeners();
    } on Object catch (_) {
      _notify(strings.errorSave, isError: true);
    }
  }

  Future<void> shareAudio() async {
    final bytes = _audioBytes;
    if (bytes == null) {
      _notify(strings.errorNoAudio, isError: true);
      return;
    }
    try {
      final path = _savedPath ?? await _fileService.saveMp3(bytes);
      _savedPath = path;
      await _fileService.shareMp3(path, strings.appTitle);
      _notify(strings.shared);
      notifyListeners();
    } on Object {
      _notify(strings.errorShare, isError: true);
    }
  }

  String _mapError(Object error) {
    if (error is SynthesisCanceledException) return strings.errorCanceled;
    if (error is SynthesisTimeoutException) return strings.errorTimeout;
    if (error is AudioPlatformUnavailable) return strings.errorAudioPlatform;
    if (error is SocketException) return strings.errorNetwork;
    final message = error.toString();
    if (message.contains('403')) return strings.errorForbidden;
    if (message.toLowerCase().contains('empty')) return strings.errorEmptyAudio;
    return strings.errorSynthesis;
  }

  void _notify(String message, {bool isError = false}) {
    onMessage?.call(message, isError: isError);
  }

  @override
  void dispose() {
    _detectTimer?.cancel();
    _playerSubscription?.cancel();
    textController.dispose();
    unawaited(_audio.dispose());
    super.dispose();
  }
}
