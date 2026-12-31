import 'dart:async';
import 'dart:convert';
import 'dart:io';

const _port = 8787;
const _openAiEndpoint = 'https://api.openai.com/v1/responses';

Future<void> main() async {
  final apiKey = Platform.environment['OPENAI_API_KEY']?.trim() ?? '';
  if (apiKey.isEmpty) {
    stderr.writeln(
      'OPENAI_API_KEY is missing. Set it in this terminal before starting the proxy.',
    );
    exitCode = 64;
    return;
  }

  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, _port);
  stdout.writeln('NoteAI OpenAI proxy running at http://127.0.0.1:$_port');
  stdout.writeln('Keep this terminal open while presenting the app.');

  await for (final request in server) {
    unawaited(_handleRequest(request, apiKey));
  }
}

Future<void> _handleRequest(HttpRequest request, String apiKey) async {
  final response = request.response;
  response.headers
    ..set(HttpHeaders.accessControlAllowOriginHeader, '*')
    ..set(HttpHeaders.accessControlAllowMethodsHeader, 'POST, OPTIONS')
    ..set(HttpHeaders.accessControlAllowHeadersHeader, 'Content-Type')
    ..set(HttpHeaders.cacheControlHeader, 'no-store');

  if (request.method == 'OPTIONS') {
    response.statusCode = HttpStatus.noContent;
    await response.close();
    return;
  }

  if (request.method != 'POST' || request.uri.path != '/v1/responses') {
    response.statusCode = HttpStatus.notFound;
    response.headers.contentType = ContentType.json;
    response.write(jsonEncode({'error': {'message': 'Proxy route not found'}}));
    await response.close();
    return;
  }

  final client = HttpClient();
  try {
    final body = await utf8.decoder.bind(request).join();
    final upstreamRequest = await client.postUrl(Uri.parse(_openAiEndpoint));
    upstreamRequest.headers
      ..set(HttpHeaders.authorizationHeader, 'Bearer $apiKey')
      ..contentType = ContentType.json;
    upstreamRequest.write(body);

    final upstreamResponse = await upstreamRequest.close();
    response.statusCode = upstreamResponse.statusCode;
    response.headers.contentType = ContentType.json;
    await response.addStream(upstreamResponse);
  } catch (error) {
    response.statusCode = HttpStatus.badGateway;
    response.headers.contentType = ContentType.json;
    response.write(
      jsonEncode({'error': {'message': 'Proxy could not reach OpenAI: $error'}}),
    );
  } finally {
    client.close(force: true);
    await response.close();
  }
}
