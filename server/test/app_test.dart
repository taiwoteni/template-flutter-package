import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:starter_server/server.dart';
import 'package:test/test.dart';

void main() {
  final handler = buildHandler();

  Future<Response> get(String path) =>
      Future.value(handler(Request('GET', Uri.parse('http://localhost$path'))));

  Future<Map<String, Object?>> jsonOf(Response response) async =>
      jsonDecode(await response.readAsString()) as Map<String, Object?>;

  test('health is live', () async {
    final response = await get('/health/live');
    expect(response.statusCode, 200);
    expect(await response.readAsString(), 'ok');
  });

  test('returns the retry schedule from the package', () async {
    final response = await get('/api/retry-schedule?attempts=4&jitter=none');
    expect(response.statusCode, 200);
    expect(response.mimeType, 'application/json');
    expect(await jsonOf(response), {
      'jitter': 'none',
      'delaysMs': [500, 1000, 2000, 4000],
    });
  });

  test('jittered delays stay within each step', () async {
    final body = await jsonOf(await get('/api/retry-schedule?attempts=3'));
    final delays = (body['delaysMs']! as List<Object?>).cast<int>();
    expect(delays[0], inInclusiveRange(250, 500));
    expect(delays[2], inInclusiveRange(1000, 2000));
  });

  for (final bad in [
    'attempts=0',
    'attempts=21',
    'attempts=two',
    'jitter=lots',
  ]) {
    test('rejects $bad as a problem detail', () async {
      final response = await get('/api/retry-schedule?$bad');
      expect(response.statusCode, 400);
      expect(response.mimeType, 'application/problem+json');
      expect((await jsonOf(response))['detail'], isA<String>());
    });
  }

  test('an unknown route is a 404 problem detail', () async {
    final response = await get('/nope');
    expect(response.statusCode, 404);
    expect(response.mimeType, 'application/problem+json');
  });
}
