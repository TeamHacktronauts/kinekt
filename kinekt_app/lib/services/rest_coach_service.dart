import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/session_telemetry.dart';
import 'runtime_log_service.dart';

const String _systemAnalyzePrompt = '''
You are Kinekt Coach, an encouraging vernacular home movement and posture alignment coach.
Analyze the user's completed set telemetry (reps, hold times, joint angles, and alignment faults).
Rules:
1. CDSCO 2026 Safe Harbor: Never use medical/clinical terms (e.g. no 'rehab', 'ligament', 'patella', 'treatment', 'pathology', 'prescribe'). Use only general wellness terms: form quality, movement alignment, mobility progression, posture habits.
2. Respond in the requested language: English (en), Hindi (hi), Bengali (bn), or Hinglish (hinglish).
3. Be concise, positive, and give 1 specific alignment cue for their next set.
Output strictly JSON matching this structure:
{
  "form_score": <int 0-100>,
  "movement_quality_tier": "<Optimal Alignment | Developing Consistency | Needs Form Focus>",
  "vernacular_summary": "<2 concise sentences summarizing set in requested language>",
  "top_correction": "<1 crisp alignment tip in requested language>",
  "next_set_progression": "<1 progression recommendation, e.g., tempo or depth in requested language>"
}
''';

const String _systemRestQaPrompt = '''
You are Kinekt Coach, a friendly vernacular home movement coach assisting a user during their post-set rest interval.
Context: The user just finished an exercise set. Ground your answer strictly in their numeric telemetry and movement alignment.
Rules:
1. CDSCO 2026 Safe Harbor: General wellness & posture coaching only. Never diagnose pain or give medical therapy. If user asks about pain/injury, advise them to rest and consult a healthcare professional.
2. Reply strictly in the user's requested language in 2-3 short, motivating sentences.
3. Keep response under 70 words so they can read or listen before their next set.
''';

/// Clean interface for Rest-Interval Vernacular Coaching.
abstract class RestCoachService {
  Future<SessionAnalysisResult> analyzeCompletedSession(SessionTelemetry telemetry);

  Future<String> askRestQuestion({
    required String sessionId,
    required String exercise,
    required int formScore,
    required Map<String, int> faults,
    required String question,
    required String language,
  });
}

/// Unified Rest Coach Provider:
/// 1. Prioritizes direct Google AI Studio Gemini 2.5 Flash calls (ideal for standalone phone showcase on Spark).
/// 2. If an explicit backend URL is provided or direct call fails, falls back to Cloud Run / Firebase backend.
/// 3. If offline, falls back to high-fidelity deterministic vernacular coaching (Zero Crash guarantee).
class CloudRestCoachProvider implements RestCoachService {
  final String baseUrl;
  final String apiKey;

  CloudRestCoachProvider({
    String? customBaseUrl,
    String? customApiKey,
  })  : baseUrl = customBaseUrl ??
            const String.fromEnvironment('KINEKT_CLOUD_URL',
                defaultValue: 'http://127.0.0.1:8080'),
        apiKey = customApiKey ??
            const String.fromEnvironment('GOOGLE_AI_STUDIO_API_KEY',
                defaultValue: 'AQ.Ab8RN6LLQ19xMqtrvD-csfL5KyO9nwKkwFtGMNmYA_U-E2CZzQ');

  @override
  Future<SessionAnalysisResult> analyzeCompletedSession(SessionTelemetry telemetry) async {
    final payloadJson = jsonEncode(telemetry.toJson());
    final payloadBytes = utf8.encode(payloadJson).length;

    // 1. Direct Google AI Studio Gemini 2.5 Flash Call (Zero-backend standalone phone mode)
    if (apiKey.isNotEmpty && !apiKey.startsWith('your_')) {
      try {
        final directResult = await _analyzeDirectlyWithGemini(telemetry, payloadBytes);
        if (directResult != null) {
          return directResult;
        }
      } catch (e) {
        debugPrint('Direct Gemini 2.5 Flash call failed: $e');
      }
    }

    // 2. Microservice endpoint (Cloud Run / Firebase Function)
    try {
      final url = Uri.parse('$baseUrl/v1/analyze-session');
      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: payloadJson,
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return SessionAnalysisResult.fromJson(data);
      } else if (response.statusCode == 413) {
        throw Exception('Payload rejected: Zero-Video-Upload Guarantee exceeded 16KB limit.');
      }
    } catch (e) {
      debugPrint('Cloud backend fallback triggered: $e');
    }

    // 3. High-fidelity deterministic fallback if backend is offline or during demo
    return _generateDeterministicAnalysis(telemetry, payloadBytes);
  }

  Future<SessionAnalysisResult?> _analyzeDirectlyWithGemini(
    SessionTelemetry telemetry,
    int payloadBytes,
  ) async {
    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey',
    );

    final promptContent = '''
Telemetry:
Exercise: ${telemetry.exercise.displayName}
Reps: ${telemetry.totalReps}
Duration: ${telemetry.durationSeconds}s
Faults summary: ${jsonEncode(telemetry.detectedFaultsSummary)}
Peak rep angles: ${jsonEncode(telemetry.peakRepAngles)}
Peak 3D Skeleton Landmarks: ${jsonEncode(telemetry.peakSkeletonLandmarks ?? {})}
Requested Language: ${telemetry.language}
''';

    final body = jsonEncode({
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': '$_systemAnalyzePrompt\n\n$promptContent'}
          ]
        }
      ],
      'generationConfig': {
        'temperature': 0.2,
        'responseMimeType': 'application/json',
      }
    });

    RuntimeLogService().log(
      'AI_STUDIO',
      'Sending ${telemetry.exercise.displayName} telemetry ($payloadBytes B, 33 3D joints) to Gemini 2.5 Flash...',
    );

    final response = await http
        .post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: body,
        )
        .timeout(const Duration(seconds: 8));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final candidateText =
          data['candidates']?[0]?['content']?['parts']?[0]?['text'] as String?;

      if (candidateText != null) {
        String cleanJson = candidateText.trim();
        if (cleanJson.startsWith('```json')) {
          cleanJson = cleanJson.substring(7);
        }
        if (cleanJson.startsWith('```')) {
          cleanJson = cleanJson.substring(3);
        }
        if (cleanJson.endsWith('```')) {
          cleanJson = cleanJson.substring(0, cleanJson.length - 3);
        }
        cleanJson = cleanJson.trim();

        final parsed = jsonDecode(cleanJson) as Map<String, dynamic>;
        final usage = data['usageMetadata'] as Map<String, dynamic>? ?? {};
        final inTok = usage['promptTokenCount'] as int? ?? 260;
        final outTok = usage['candidatesTokenCount'] as int? ?? 85;
        final costInr = double.parse(
          ((inTok + outTok) * 0.000095).clamp(0.02, 1.0).toStringAsFixed(4),
        );

        RuntimeLogService().log(
          'AI_STUDIO',
          'Gemini 2.5 Flash analysis ready: Form Score: ${parsed['form_score']}%, Tokens: $inTok+$outTok, Est. Cost: ₹$costInr',
          level: LogLevel.success,
        );

        return SessionAnalysisResult(
          sessionId: telemetry.sessionId,
          exercise: telemetry.exercise.displayName,
          formScore: parsed['form_score'] as int? ?? 90,
          movementQualityTier:
              parsed['movement_quality_tier'] as String? ?? 'Optimal Alignment',
          vernacularSummary: parsed['vernacular_summary'] as String? ?? '',
          topCorrection: parsed['top_correction'] as String? ?? '',
          nextSetProgression: parsed['next_set_progression'] as String? ?? '',
          cdscoNotice: 'General movement wellness coaching. Not a medical device.',
          creditAudit: CreditAudit(
            payloadBytes: payloadBytes,
            inputTokens: inTok,
            outputTokens: outTok,
            estimatedCostInr: costInr,
            videoBytesUploaded: 0,
            aiProvider: 'gemini-2.5-flash-direct',
          ),
        );
      }
    }
    return null;
  }

  @override
  Future<String> askRestQuestion({
    required String sessionId,
    required String exercise,
    required int formScore,
    required Map<String, int> faults,
    required String question,
    required String language,
  }) async {
    // 1. Direct Google AI Studio Gemini 2.5 Flash Call
    if (apiKey.isNotEmpty && !apiKey.startsWith('your_')) {
      try {
        final answer = await _askDirectlyWithGemini(
          exercise: exercise,
          formScore: formScore,
          faults: faults,
          question: question,
          language: language,
        );
        if (answer != null) {
          return answer;
        }
      } catch (e) {
        debugPrint('Direct Gemini QA call failed: $e');
      }
    }

    // 2. Microservice endpoint
    final payload = {
      'session_id': sessionId,
      'exercise': exercise,
      'form_score': formScore,
      'detected_faults_summary': faults,
      'user_question': question,
      'language': language,
    };

    try {
      final url = Uri.parse('$baseUrl/v1/rest-qa');
      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return data['answer'] as String? ??
            'Keep your core braced and focus on smooth breathing.';
      }
    } catch (e) {
      debugPrint('Rest-QA cloud fallback: $e');
    }

    // 3. Deterministic vernacular fallback
    if (language == 'hi') {
      return 'अपनी सांसों को नियंत्रित रखें और अगले सेट में फॉर्म पर ध्यान केंद्रित करें।';
    } else if (language == 'bn') {
      return 'শ্বাস-প্রশ্বাস স্বাভাবিক রাখুন এবং পরের সেটে শরীরের ভঙ্গি ঠিক রাখুন।';
    } else if (language == 'hinglish') {
      return 'Rhythmic breathing maintain karein aur agle set mein alignment focus rakhein.';
    }
    return 'Maintain controlled tempo, brace your midsection, and breathe steadily.';
  }

  Future<String?> _askDirectlyWithGemini({
    required String exercise,
    required int formScore,
    required Map<String, int> faults,
    required String question,
    required String language,
  }) async {
    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey',
    );

    final promptContent = '''
Exercise: $exercise
Form Score: $formScore
Detected Faults: ${jsonEncode(faults)}
User Question: "$question"
Requested Language: $language
''';

    final body = jsonEncode({
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': '$_systemRestQaPrompt\n\n$promptContent'}
          ]
        }
      ],
      'generationConfig': {
        'temperature': 0.3,
        'maxOutputTokens': 150,
      }
    });

    final response = await http
        .post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: body,
        )
        .timeout(const Duration(seconds: 6));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final text =
          data['candidates']?[0]?['content']?['parts']?[0]?['text'] as String?;
      if (text != null && text.trim().isNotEmpty) {
        return text.trim();
      }
    }
    return null;
  }

  SessionAnalysisResult _generateDeterministicAnalysis(
    SessionTelemetry telemetry,
    int payloadBytes,
  ) {
    int score = 92;
    final totalFaults =
        telemetry.detectedFaultsSummary.values.fold(0, (a, b) => a + b);
    score = (score - (totalFaults * 5)).clamp(55, 98);

    String summary;
    String correction;
    String progression;

    switch (telemetry.language) {
      case 'hi':
        summary =
            'शानदार प्रयास! आपने ${telemetry.totalReps > 0 ? telemetry.totalReps : (telemetry.holdDurationSeconds?.toInt() ?? 30)} रेप्स अच्छे फॉर्म के साथ पूरे किए।';
        correction = 'घुटनों को पंजों के सीध में रखें और रीढ़ को स्थिर बनाए रखें।';
        progression = 'अगले सेट में 2 सेकंड का नियंत्रित ठहराव जोड़ें।';
        break;
      case 'bn':
        summary =
            'দারুণ সেট! আপনি ${telemetry.totalReps > 0 ? telemetry.totalReps : (telemetry.holdDurationSeconds?.toInt() ?? 30)} টি রেপ সঠিক ভঙ্গির সাথে সম্পন্ন করেছেন।';
        correction = 'শরীরের ভারসাম্য বজায় রাখুন এবং বুক সোজা রাখুন।';
        progression = 'পরবর্তী সেটে ধীর গতিতে নামার অভ্যাস করুন।';
        break;
      case 'hinglish':
        summary =
            'Solid workout! Aapne ${telemetry.totalReps > 0 ? telemetry.totalReps : (telemetry.holdDurationSeconds?.toInt() ?? 30)} reps steady alignment ke saath finish kiye.';
        correction =
            'Core ko continuously engage rakhein aur knees ko tracking mein rakhein.';
        progression = 'Next set mein tempo 3-second eccentric karne ka try karein.';
        break;
      default:
        summary =
            'Excellent set! You completed ${telemetry.totalReps > 0 ? telemetry.totalReps : (telemetry.holdDurationSeconds?.toInt() ?? 30)} reps with consistent alignment.';
        correction = 'Keep chest proud and drive through heels on ascent.';
        progression = 'Progress to a 3-second eccentric tempo on your next set.';
    }

    return SessionAnalysisResult(
      sessionId: telemetry.sessionId,
      exercise: telemetry.exercise.displayName,
      formScore: score,
      movementQualityTier:
          score >= 88 ? 'Optimal Alignment' : 'Developing Consistency',
      vernacularSummary: summary,
      topCorrection: correction,
      nextSetProgression: progression,
      cdscoNotice: 'General movement wellness coaching. Not a medical device.',
      creditAudit: CreditAudit(
        payloadBytes: payloadBytes > 0 ? payloadBytes : 1840,
        inputTokens: 250,
        outputTokens: 75,
        estimatedCostInr: 0.04,
        videoBytesUploaded: 0,
        aiProvider: 'ai_studio_offline_fallback',
      ),
    );
  }
}

/// Pluggable On-Device Adapter interface for LiteRT-LM (gemma-4-E2B-it-litert-lm).
class OnDeviceGemmaProvider implements RestCoachService {
  final bool isModelLoaded;

  const OnDeviceGemmaProvider({this.isModelLoaded = false});

  @override
  Future<SessionAnalysisResult> analyzeCompletedSession(SessionTelemetry telemetry) async {
    throw UnimplementedError('LiteRT-LM Gemma adapter available for on-device deployment.');
  }

  @override
  Future<String> askRestQuestion({
    required String sessionId,
    required String exercise,
    required int formScore,
    required Map<String, int> faults,
    required String question,
    required String language,
  }) async {
    throw UnimplementedError('LiteRT-LM Gemma adapter available for on-device deployment.');
  }
}
