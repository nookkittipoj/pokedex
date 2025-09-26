import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:googleapis/logging/v2.dart';
import 'package:googleapis_auth/auth_io.dart';
import 'package:logger/logger.dart';
import 'package:opentelemetry/api.dart' as otel;

class GoogleCloudLoggingService {
  LoggingApi? _api;
  bool _initialized = false;

  late final String projectId;

  GoogleCloudLoggingService();

  Future<void> init() async {
    if (_initialized) return;

    final credsString = dotenv.env['GOOGLE_LOG_CREDENTIALS'];
    if (credsString == null || credsString.isEmpty) {
      throw StateError(
        'Missing GOOGLE_LOG_CREDENTIALS in environment variables.',
      );
    }

    final serviceAccountJson = jsonDecode(credsString) as Map<String, dynamic>;

    projectId = serviceAccountJson['project_id'] as String;

    final creds = ServiceAccountCredentials.fromJson(serviceAccountJson);
    final client = await clientViaServiceAccount(
      creds,
      [LoggingApi.loggingWriteScope],
    );

    _api = LoggingApi(client);
    _initialized = true;
  }

  Future<void> writeLog(
    Level level,
    String message, {
    Map<String, String>? labels,
  }) async {
    if (!_initialized) return;

    // final ctx = otel.Context.current;
    // final span = otel.Span.newFromContext(ctx);

    // final traceId = span.spanContext.traceId;
    // final spanId = span.spanContext.spanId;

    final env = kReleaseMode ? 'prod' : 'dev';

    final entry = LogEntry()
      ..logName = 'projects/$projectId/logs/flutter_app'
      ..resource = (MonitoredResource()..type = 'global')
      ..severity = _mapSeverity(level)
      ..jsonPayload = {'message': message}
      ..labels = {
        'project_id': projectId,
        'level': level.name.toUpperCase(),
        'environment': env,
        'user_id': 'your-app-user-id',
        'app_instance_id': 'your-app-instance-id',
        ...?labels,
      };

    final req = WriteLogEntriesRequest()..entries = [entry];
    await _api!.entries.write(req);
  }

  String _mapSeverity(Level level) {
    switch (level) {
      case Level.verbose:
      case Level.debug:
        return 'DEBUG';
      case Level.info:
        return 'INFO';
      case Level.warning:
        return 'WARNING';
      case Level.error:
        return 'ERROR';
      case Level.wtf:
        return 'CRITICAL';
      default:
        return 'DEFAULT';
    }
  }
}
