// 순수 Dart 모델. Flutter를 import하지 않는다.

/// 음성 속도 (docs/02_기능_명세.md 6.3절)
enum SpeechSpeed {
  slow(0.4),
  normal(0.5),
  fast(0.6);

  const SpeechSpeed(this.ttsRate);

  /// flutter_tts 기준 (Android 보통 속도 0.5)
  final double ttsRate;
}

/// 앱 전체 설정 (docs/02 6.3절, 7장 / docs/03 S5)
class AppSettings {
  const AppSettings({
    this.sound = true,
    this.vibration = true,
    this.voice = true,
    this.countdownSeconds = 3,
    this.secondTicksTime = false,
    this.secondTicksReps = false,
    this.speechSpeed = SpeechSpeed.normal,
    this.voiceVolume = 1,
    this.keepScreenOn = true,
    this.language,
    this.voices = const {},
  });

  final bool sound;
  final bool vibration;
  final bool voice;

  /// 0, 3, 5 중 하나
  final int countdownSeconds;

  /// 1초마다 째깍 소리 (시간 모드 / 횟수 모드 루틴)
  final bool secondTicksTime;
  final bool secondTicksReps;

  final SpeechSpeed speechSpeed;

  /// 음성 안내 크기. 0(무음) ~ 1(최대), 0.1 단위. 비프음과는 따로다.
  final double voiceVolume;

  /// 진행 화면이 열려 있는 동안 화면 꺼짐 방지
  final bool keepScreenOn;

  /// 화면·음성 언어 코드 ("ko", "en"). null이면 기기 언어를 따른다.
  final String? language;

  /// TTS 언어("ko-KR")별로 고른 기기 음성 이름. 없으면 엔진 기본 음성.
  final Map<String, String> voices;

  static const countdownChoices = [0, 3, 5];
  static const languageChoices = ['ko', 'en'];

  /// 슬라이더 칸 수. 0.1(10%) 간격.
  static const voiceVolumeSteps = 10;

  /// 0~1 사이로 맞춘 뒤 10% 단위로 반올림한다. NaN·무한대는 1.
  static double snapVoiceVolume(double v) {
    if (v.isNaN || v.isInfinite) return 1;
    final step = (v.clamp(0.0, 1.0) * voiceVolumeSteps).round().clamp(
      0,
      voiceVolumeSteps,
    );
    return step / voiceVolumeSteps;
  }

  AppSettings copyWith({
    bool? sound,
    bool? vibration,
    bool? voice,
    int? countdownSeconds,
    bool? secondTicksTime,
    bool? secondTicksReps,
    SpeechSpeed? speechSpeed,
    double? voiceVolume,
    bool? keepScreenOn,
    Map<String, String>? voices,
  }) => AppSettings(
    sound: sound ?? this.sound,
    vibration: vibration ?? this.vibration,
    voice: voice ?? this.voice,
    countdownSeconds: countdownSeconds ?? this.countdownSeconds,
    secondTicksTime: secondTicksTime ?? this.secondTicksTime,
    secondTicksReps: secondTicksReps ?? this.secondTicksReps,
    speechSpeed: speechSpeed ?? this.speechSpeed,
    voiceVolume: voiceVolume ?? this.voiceVolume,
    keepScreenOn: keepScreenOn ?? this.keepScreenOn,
    language: language,
    voices: voices ?? this.voices,
  );

  /// [ttsLanguage]의 음성을 고른다. null이면 기본 음성으로 되돌린다.
  AppSettings withVoice(String ttsLanguage, String? name) => copyWith(
    voices: {
      for (final e in voices.entries)
        if (e.key != ttsLanguage) e.key: e.value,
      ttsLanguage: ?name,
    },
  );

  /// [copyWith]로는 null(기기 언어)로 되돌릴 수 없어 따로 둔다
  AppSettings withLanguage(String? language) => AppSettings(
    sound: sound,
    vibration: vibration,
    voice: voice,
    countdownSeconds: countdownSeconds,
    secondTicksTime: secondTicksTime,
    secondTicksReps: secondTicksReps,
    speechSpeed: speechSpeed,
    voiceVolume: voiceVolume,
    keepScreenOn: keepScreenOn,
    language: languageChoices.contains(language) ? language : null,
    voices: voices,
  );

  Map<String, Object?> toJson() => {
    'sound': sound,
    'vibration': vibration,
    'voice': voice,
    'countdownSeconds': countdownSeconds,
    'secondTicksTime': secondTicksTime,
    'secondTicksReps': secondTicksReps,
    'speechSpeed': speechSpeed.name,
    'voiceVolume': voiceVolume,
    'keepScreenOn': keepScreenOn,
    'language': language,
    'voices': voices,
  };

  /// 빠지거나 이상한 값은 기본값으로
  factory AppSettings.fromJson(Map<String, Object?> j) {
    const d = AppSettings();
    final cd = (j['countdownSeconds'] as num?)?.toInt();
    return AppSettings(
      sound: j['sound'] as bool? ?? d.sound,
      vibration: j['vibration'] as bool? ?? d.vibration,
      voice: j['voice'] as bool? ?? d.voice,
      countdownSeconds: countdownChoices.contains(cd)
          ? cd!
          : d.countdownSeconds,
      secondTicksTime: j['secondTicksTime'] as bool? ?? d.secondTicksTime,
      secondTicksReps: j['secondTicksReps'] as bool? ?? d.secondTicksReps,
      speechSpeed:
          SpeechSpeed.values
              .where((e) => e.name == j['speechSpeed'])
              .firstOrNull ??
          d.speechSpeed,
      voiceVolume: j['voiceVolume'] is num
          ? snapVoiceVolume((j['voiceVolume'] as num).toDouble())
          : d.voiceVolume,
      keepScreenOn: j['keepScreenOn'] as bool? ?? d.keepScreenOn,
      language: languageChoices.contains(j['language'])
          ? j['language'] as String
          : null,
      voices: {
        if (j['voices'] case final Map<String, Object?> m)
          for (final e in m.entries)
            if (e.value case final String name) e.key: name,
      },
    );
  }
}
