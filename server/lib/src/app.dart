import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:starter_package/starter_package.dart';

/// The most retries one request may ask for.
const maxAttempts = 20;

/// Builds the server's handler. Tests call it directly, with no open port.
Handler buildHandler() {
  final router = Router()
    ..get('/health/live', (Request _) => Response.ok('ok'))
    ..get('/api/retry-schedule', _retrySchedule);

  return const Pipeline().addMiddleware(_jsonErrors()).addHandler(router.call);
}

/// GET /api/retry-schedule?attempts=5&jitter=none: the delays the package's [Backoff] gives.
Response _retrySchedule(Request request) {
  final query = request.url.queryParameters;
  final attempts = int.tryParse(query['attempts'] ?? '5');
  if (attempts == null || attempts < 1 || attempts > maxAttempts) {
    return _problem(
      400,
      'attempts must be a whole number from 1 to $maxAttempts',
    );
  }
  final jitterName = query['jitter'] ?? Jitter.equal.name;
  final jitter = Jitter.values.where((j) => j.name == jitterName).firstOrNull;
  if (jitter == null) {
    return _problem(
      400,
      'jitter must be one of ${Jitter.values.map((j) => j.name).join(', ')}',
    );
  }
  final backoff = Backoff(jitter: jitter);
  return _json(200, {
    'jitter': jitter.name,
    'delaysMs': [for (final d in backoff.schedule(attempts)) d.inMilliseconds],
  });
}

/// Unknown routes and uncaught errors become JSON problem details (RFC 9457), never a stack trace.
Middleware _jsonErrors() =>
    (inner) => (request) async {
      try {
        final response = await inner(request);
        return response.statusCode == 404 &&
                response.mimeType != 'application/problem+json'
            ? _problem(
                404,
                'no route for ${request.method} /${request.url.path}',
              )
            : response;
      } on Object catch (error, stack) {
        // The details go to the log, not to the caller.
        stderr.writeln(
          'error handling ${request.method} /${request.url.path}: $error\n$stack',
        );
        return _problem(500, 'internal error');
      }
    };

Response _json(int status, Object body, {String type = 'application/json'}) =>
    Response(status, body: jsonEncode(body), headers: {'content-type': type});

Response _problem(int status, String detail) => _json(status, {
  'status': status,
  'title': status >= 500 ? 'Server error' : 'Bad request',
  'detail': detail,
}, type: 'application/problem+json');
