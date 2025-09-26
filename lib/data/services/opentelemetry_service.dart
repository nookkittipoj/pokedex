import 'package:opentelemetry/api.dart';
import 'package:opentelemetry/sdk.dart';

class OpentelemetryService {
  static final OpentelemetryService _instance =
      OpentelemetryService._internal();

  factory OpentelemetryService() => _instance;

  Tracer? _tracer;

  OpentelemetryService._internal();

  Future<void> init() async {
    final tracerProvider = TracerProviderBase(processors: [
      BatchSpanProcessor(
          CollectorExporter(Uri.parse('http://34.87.148.120:32787/v1/traces'))),
      SimpleSpanProcessor(ConsoleExporter())
    ]);

    registerGlobalTracerProvider(tracerProvider);
    _tracer = globalTracerProvider.getTracer('instrumentation-name');
  }

  Tracer get tracer {
    if (_tracer == null) {
      throw Exception(
          'OpentelemetryService not initialized. Call init() first.');
    }
    return _tracer!;
  }

  // Helper for creating spans
  Future<T> traceSpan<T>(String name, Future<T> Function(Span) action) async {
    final span = tracer.startSpan(name);
    try {
      return await action(span);
    } finally {
      span.end();
    }
  }
}
