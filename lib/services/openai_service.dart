import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/summary.dart';

class OpenAIServiceException implements Exception {
  final String message;

  const OpenAIServiceException(this.message);

  @override
  String toString() => message;
}

class OpenAIService {
  OpenAIService({
    http.Client? client,
    String? apiKey,
    String? model,
    Uri? endpoint,
    Duration timeout = const Duration(seconds: 90),
  })  : _client = client ?? http.Client(),
        _ownsClient = client == null,
        _apiKey = apiKey ?? const String.fromEnvironment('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'),
        
        _model = model ??
            const String.fromEnvironment(
              'OPENAI_MODEL',
              defaultValue: 'gpt-6-luna',
            ),
        _endpoint = endpoint ?? Uri.parse('https://api.openai.com/v1/responses'),
        _timeout = timeout;

  final http.Client _client;
  final bool _ownsClient;
  final String _apiKey;
  final String _model;
  final Uri _endpoint;
  final Duration _timeout;

  Future<Summary> summarize({
    required String originalText,
    required String summaryLength,
  }) async {
    final notes = originalText.trim();
    if (notes.isEmpty) {
      throw const OpenAIServiceException('Please enter notes to summarize.');
    }
    if (_apiKey.trim().isEmpty) {
      throw const OpenAIServiceException(
        'OpenAI is not configured. Start the app with OPENAI_API_KEY.',
      );
    }
    if (_model.trim().isEmpty) {
      throw const OpenAIServiceException('No OpenAI model is configured.');
    }

    final requestBody = <String, Object?>{
      'model': _model,
      'instructions': _buildInstructions(summaryLength),
      'input': notes,
      'text': {
        'format': {
          'type': 'json_schema',
          'name': 'note_summary',
          'strict': true,
          'schema': {
            'type': 'object',
            'properties': {
              'title': {'type': 'string'},
              'summary': {'type': 'string'},
              'keyPoints': {
                'type': 'array',
                'items': {'type': 'string'},
              },
            },
            'required': ['title', 'summary', 'keyPoints'],
            'additionalProperties': false,
          },
        },
      },
    };

    late http.Response response;
    try {
      response = await _client
          .post(
            _endpoint,
            headers: {
              'Authorization': 'Bearer $_apiKey',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(_timeout);
    } on TimeoutException {
      throw const OpenAIServiceException(
        'The summarization request timed out. Please try again.',
      );
    } on http.ClientException {
      throw const OpenAIServiceException(
        'Could not connect to OpenAI. Check your internet connection.',
      );
    } catch (_) {
      throw const OpenAIServiceException(
        'Could not connect to OpenAI. Please try again.',
      );
    }

    final responseBody = _decodeObject(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw OpenAIServiceException(_messageForStatus(response.statusCode, responseBody));
    }

    if (responseBody['status'] == 'incomplete') {
      throw const OpenAIServiceException(
        'OpenAI returned an incomplete summary. Please try again.',
      );
    }

    final jsonText = _extractOutputText(responseBody);
    if (jsonText == null || jsonText.trim().isEmpty) {
      throw const OpenAIServiceException(
        'OpenAI returned an empty summary. Please try again.',
      );
    }

    final structured = _decodeObject(jsonText);
    final title = structured['title'];
    final summaryText = structured['summary'];
    final rawKeyPoints = structured['keyPoints'];
    if (title is! String || title.trim().isEmpty ||
        summaryText is! String || summaryText.trim().isEmpty ||
        rawKeyPoints is! List || rawKeyPoints.isEmpty ||
        rawKeyPoints.any((point) => point is! String || point.trim().isEmpty)) {
      throw const OpenAIServiceException(
        'OpenAI returned an incomplete summary format. Please try again.',
      );
    }

    return Summary(
      title: title.trim(),
      originalText: notes,
      summaryText: summaryText.trim(),
      keyPoints: rawKeyPoints.cast<String>(),
      summaryLength: summaryLength,
      createdAt: DateTime.now(),
    );
  }

  String _buildInstructions(String summaryLength) {
    final lengthGuidance = switch (summaryLength) {
      'Short' => 'Produce a concise summary containing only the most important information.',
      'Detailed' => 'Produce a comprehensive summary covering important explanations, definitions, examples and supporting information.',
      _ => 'Produce a balanced summary covering the main ideas and important supporting details.',
    };

    return '''You are NoteAI, an educational summarization assistant.

Summarize only the notes provided by the user. Preserve the original meaning and do not invent unsupported information. Retain important definitions, technical terminology, formulas and examples when present. Use simple, student-friendly English, organize ideas logically, extract important concepts, and avoid repetition or unrelated explanations.

Requested length: $summaryLength.
$lengthGuidance

Return only the requested structured result.''';
  }

  Map<String, dynamic> _decodeObject(String value) {
    try {
      final decoded = jsonDecode(value);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } on FormatException {
      // Handled below with a user-safe error.
    }
    throw const OpenAIServiceException(
      'OpenAI returned malformed summary data. Please try again.',
    );
  }

  String? _extractOutputText(Map<String, dynamic> responseBody) {
    final output = responseBody['output'];
    if (output is! List) return null;

    for (final item in output) {
      if (item is! Map) continue;
      final content = item['content'];
      if (content is! List) continue;
      for (final part in content) {
        if (part is! Map) continue;
        if (part['type'] == 'refusal') {
          throw const OpenAIServiceException(
            'OpenAI refused to summarize this content.',
          );
        }
        if (part['type'] == 'output_text' && part['text'] is String) {
          return part['text'] as String;
        }
      }
    }
    return null;
  }

  String _messageForStatus(int statusCode, Map<String, dynamic> body) {
    final error = body['error'];
    final code = error is Map ? error['code']?.toString() : null;
    switch (statusCode) {
      case 401:
        return 'The OpenAI API key was rejected. Check your configuration.';
      case 403:
        return 'OpenAI denied permission for this request.';
      case 429:
        if (code == 'insufficient_quota') {
          return 'OpenAI quota or billing is unavailable for this account.';
        }
        return 'OpenAI rate limit reached. Please wait and try again.';
      default:
        if (statusCode >= 500) {
          return 'OpenAI is temporarily unavailable. Please try again.';
        }
        return 'OpenAI could not process the request (HTTP $statusCode).';
    }
  }

  void dispose() {
    if (_ownsClient) _client.close();
  }
}
