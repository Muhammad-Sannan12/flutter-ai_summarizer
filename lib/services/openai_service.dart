import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

import '../models/summary.dart';

class OpenAIServiceException implements Exception {
  final String message;

  const OpenAIServiceException(this.message);

  @override
  String toString() => message;
}

class OpenAIService {
  static const _defaultEndpoint = 'https://api.openai.com/v1/responses';

  OpenAIService({
    http.Client? client,
    String? apiKey,
    String? model,
    Uri? endpoint,
    this.timeout = const Duration(seconds: 90),
  })  : _client = client ?? http.Client(),
        _ownsClient = client == null,
        _apiKey = apiKey ?? const String.fromEnvironment('OPENAI_API_KEY'),
        _model = model ??
            const String.fromEnvironment(
              'OPENAI_MODEL',
              defaultValue: 'gpt-6-luna',
            ),
        _endpoint = endpoint ?? _configuredEndpoint();

  final http.Client _client;
  final bool _ownsClient;
  final String _apiKey;
  final String _model;
  final Uri _endpoint;
  final Duration timeout;

  Future<Summary> summarize({
    required String originalText,
    required String summaryLength,
    String outputStyle = 'Bullets',
    String language = 'English',
  }) async {
    final notes = originalText.trim();
    if (notes.isEmpty) {
      throw const OpenAIServiceException('Please enter notes to summarize.');
    }
    if (_apiKey.trim().isEmpty && _endpoint.toString() == _defaultEndpoint) {
      throw const OpenAIServiceException(
        'OpenAI is not configured. Start the app with OPENAI_API_KEY.',
      );
    }
    if (_model.trim().isEmpty) {
      throw const OpenAIServiceException('No OpenAI model is configured.');
    }

    final requestBody = <String, Object?>{
      'model': _model,
      'instructions': _buildInstructions(summaryLength, outputStyle, language),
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
      final headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };
      if (_apiKey.trim().isNotEmpty) {
        headers['Authorization'] = 'Bearer $_apiKey';
      }
      response = await _client
          .post(
            _endpoint,
            headers: headers,
            body: jsonEncode(requestBody),
          )
          .timeout(timeout);
    } on TimeoutException {
      throw const OpenAIServiceException(
        'The summarization request timed out. Please try again.',
      );
    } on http.ClientException {
      if (kIsWeb && _endpoint.host == '127.0.0.1' && _endpoint.port == 8787) {
        throw const OpenAIServiceException(
          'The local OpenAI proxy is not running. Start it with: dart run tool/openai_proxy.dart',
        );
      }
      throw const OpenAIServiceException(
        'Could not connect to OpenAI. Check your internet connection.',
      );
    } catch (_) {
      throw const OpenAIServiceException(
        'Could not connect to OpenAI. Please try again.',
      );
    }

    final responseBody = _tryDecodeObject(response.body) ?? <String, dynamic>{};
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
      language: language,
      createdAt: DateTime.now(),
    );
  }

  String _buildInstructions(
    String summaryLength,
    String outputStyle,
    String language,
  ) {
    final lengthGuidance = switch (summaryLength) {
      'Short' => 'Produce a concise summary containing only the most important information.',
      'Detailed' => 'Produce a comprehensive summary covering important explanations, definitions, examples and supporting information.',
      _ => 'Produce a balanced summary covering the main ideas and important supporting details.',
    };

    final styleGuidance = switch (outputStyle) {
      'Paragraph' => 'Write the summary as continuous, readable paragraphs and avoid bullet formatting.',
      'Takeaways' => 'Focus on the most important lessons, conclusions and actionable learning points.',
      _ => 'Organize the summary with meaningful bullet points where appropriate.',
    };
    final languageGuidance = language == 'Urdu'
        ? 'Write the title, summary and key points in clear Urdu. Preserve technical terms, formulas and important concepts accurately.'
        : 'Write the title, summary and key points in simple, student-friendly English.';

    return '''You are NoteAI, an educational summarization assistant.

Summarize only the notes provided by the user. Preserve the original meaning and do not invent unsupported information. Retain important definitions, technical terminology, formulas and examples when present. Use simple, student-friendly English, organize ideas logically, extract important concepts, and avoid repetition or unrelated explanations.

Requested length: $summaryLength.
$lengthGuidance
$styleGuidance
$languageGuidance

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

  Map<String, dynamic>? _tryDecodeObject(String value) {
    try {
      final decoded = jsonDecode(value);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } on FormatException {
      return null;
    }
    return null;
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
    final providerMessage = error is Map ? error['message']?.toString() : null;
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
        if (providerMessage != null && providerMessage.trim().isNotEmpty) {
          return 'OpenAI error: $providerMessage';
        }
        return 'OpenAI could not process the request (HTTP $statusCode).';
    }
  }

  static Uri _configuredEndpoint() {
    const configured = String.fromEnvironment('OPENAI_ENDPOINT');
    final value = configured.trim();
    if (value.isEmpty) {
      return kIsWeb
          ? Uri.parse('http://127.0.0.1:8787/v1/responses')
          : Uri.parse(_defaultEndpoint);
    }
    final parsed = Uri.tryParse(value);
    if (parsed != null && (parsed.scheme == 'https' || parsed.scheme == 'http')) {
      return parsed;
    }
    return Uri.parse(_defaultEndpoint);
  }

  void dispose() {
    if (_ownsClient) _client.close();
  }
}
