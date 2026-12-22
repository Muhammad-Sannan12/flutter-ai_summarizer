import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:ai_summarizer/services/openai_service.dart';

void main() {
  final structuredSummary = jsonEncode({
    'title': 'Photosynthesis',
    'summary': 'Plants convert light energy into chemical energy.',
    'keyPoints': ['Light energy is captured', 'Glucose is produced'],
  });

  http.Response successResponse() => http.Response(
        jsonEncode({
          'status': 'completed',
          'output': [
            {
              'type': 'message',
              'content': [
                {'type': 'output_text', 'text': structuredSummary},
              ],
            },
          ],
        }),
        200,
        headers: {'content-type': 'application/json'},
      );

  test('parses a structured Responses API summary', () async {
    late http.Request capturedRequest;
    final service = OpenAIService(
      apiKey: 'test-key',
      client: MockClient((request) async {
        capturedRequest = request;
        return successResponse();
      }),
    );

    final summary = await service.summarize(
      originalText: 'Plants use sunlight to make food.',
      summaryLength: 'Short',
    );
    final requestBody = jsonDecode(capturedRequest.body) as Map<String, dynamic>;

    expect(summary.title, 'Photosynthesis');
    expect(summary.keyPoints, ['Light energy is captured', 'Glucose is produced']);
    expect(summary.originalText, 'Plants use sunlight to make food.');
    expect(requestBody['model'], 'gpt-6-luna');
    expect(requestBody['text']['format']['type'], 'json_schema');
    expect(capturedRequest.headers['authorization'], 'Bearer test-key');
  });

  test('rejects missing API configuration before making a request', () async {
    final service = OpenAIService(
      apiKey: '',
      client: MockClient((_) async => http.Response('{}', 200)),
    );

    expect(
      () => service.summarize(originalText: 'Notes', summaryLength: 'Medium'),
      throwsA(isA<OpenAIServiceException>()),
    );
  });

  test('maps invalid key and quota errors to safe messages', () async {
    final unauthorized = OpenAIService(
      apiKey: 'bad-key',
      client: MockClient((_) async => http.Response('{"error":{}}', 401)),
    );
    final quota = OpenAIService(
      apiKey: 'test-key',
      client: MockClient((_) async => http.Response(
        '{"error":{"code":"insufficient_quota"}}',
        429,
      )),
    );

    expect(
      () => unauthorized.summarize(originalText: 'Notes', summaryLength: 'Medium'),
      throwsA(isA<OpenAIServiceException>()),
    );
    expect(
      () => quota.summarize(originalText: 'Notes', summaryLength: 'Medium'),
      throwsA(isA<OpenAIServiceException>()),
    );
  });

  test('rejects malformed and empty model output', () async {
    final malformed = OpenAIService(
      apiKey: 'test-key',
      client: MockClient((_) async => http.Response(
        jsonEncode({'output': []}),
        200,
      )),
    );
    final invalidJson = OpenAIService(
      apiKey: 'test-key',
      client: MockClient((_) async => http.Response(
        jsonEncode({
          'output': [
            {'content': [{'type': 'output_text', 'text': '{bad'}]},
          ],
        }),
        200,
      )),
    );

    expect(
      () => malformed.summarize(originalText: 'Notes', summaryLength: 'Medium'),
      throwsA(isA<OpenAIServiceException>()),
    );
    expect(
      () => invalidJson.summarize(originalText: 'Notes', summaryLength: 'Medium'),
      throwsA(isA<OpenAIServiceException>()),
    );
  });
}
