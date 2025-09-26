import 'package:opentelemetry/api.dart';
import 'package:pokedex_clean_architecture/data/services/opentelemetry_service.dart';

class LoggingService {
  /// Logs an event under the given span (parentSpan). If parentSpan is null, creates a new root span.
  static void log(
    String message,
    Map<String, Object>? attributes, {
    Span? parentSpan,
  }) {
    // If parentSpan exists, just add an event to it
    if (parentSpan != null) {
      if (attributes != null) {
        for (var e in attributes.entries) {
          final value = e.value;
          if (value is String)
            parentSpan.setAttribute(Attribute.fromString(e.key, value));
          else if (value is int)
            parentSpan.setAttribute(Attribute.fromInt(e.key, value));
          else if (value is double)
            parentSpan.setAttribute(Attribute.fromDouble(e.key, value));
          else if (value is bool)
            parentSpan.setAttribute(Attribute.fromBoolean(e.key, value));
          else
            throw ArgumentError(
                'Unsupported attribute type: ${value.runtimeType}');
        }
      }
      parentSpan.addEvent(message);
    } else {
      // No parentSpan, create a new root span
      final span = OpentelemetryService().tracer.startSpan('log_event');

      if (attributes != null) {
        for (var e in attributes.entries) {
          final value = e.value;
          if (value is String)
            span.setAttribute(Attribute.fromString(e.key, value));
          else if (value is int)
            span.setAttribute(Attribute.fromInt(e.key, value));
          else if (value is double)
            span.setAttribute(Attribute.fromDouble(e.key, value));
          else if (value is bool)
            span.setAttribute(Attribute.fromBoolean(e.key, value));
          else
            throw ArgumentError(
                'Unsupported attribute type: ${value.runtimeType}');
        }
      }

      span.addEvent(message);
      span.end();
    }
  }
}
