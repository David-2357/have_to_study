import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import '../domain/local_cast_models.dart';
import 'local_cast_youtube_assets.dart';

typedef LocalCastSnapshotBuilder = Map<String, dynamic> Function();
typedef LocalCastCommandHandler = Future<({String? toast, bool isError})?>
    Function(
  String clientId,
  String command,
  Map<String, dynamic> payload,
);

class _PairedClientRecord {
  final String id;
  final String token;
  String deviceName;
  String remoteIp;
  final DateTime pairedAt;
  final Set<WebSocket> sockets = <WebSocket>{};

  _PairedClientRecord({
    required this.id,
    required this.token,
    required this.deviceName,
    required this.remoteIp,
    required this.pairedAt,
  });

  PairedCastClient toModel() => PairedCastClient(
        id: id,
        deviceName: deviceName,
        remoteIp: remoteIp,
        pairedAt: pairedAt,
        isConnected: sockets.isNotEmpty,
      );
}

class LocalCastServer {
  static const int defaultPreferredPort = 8787;
  static const int maxFailedPinAttempts = 5;
  static const Duration rateLimitWindow = Duration(seconds: 60);
  static const int maxRequestBodyBytes = 8192;

  final Random _secureRandom = Random.secure();
  final String Function() _htmlBuilder;
  final LocalCastSnapshotBuilder _buildSnapshot;
  final LocalCastCommandHandler _onCommand;
  final void Function() _onClientsChanged;
  final Future<Uint8List?> Function()? _faviconLoader;

  HttpServer? _httpServer;
  String _pairingPin = '';
  int? _boundPort;
  Uint8List? _cachedFavicon;
  bool _faviconLoaded = false;

  final Map<String, _PairedClientRecord> _clientsByToken = {};
  final Map<String, _PairedClientRecord> _clientsById = {};
  final Map<String, List<DateTime>> _failedPinAttemptsByIp = {};

  LocalCastServer({
    required String Function() htmlBuilder,
    required LocalCastSnapshotBuilder buildSnapshot,
    required LocalCastCommandHandler onCommand,
    required void Function() onClientsChanged,
    Future<Uint8List?> Function()? faviconLoader,
  }) :
        // ignore: prefer_initializing_formals
        _htmlBuilder = htmlBuilder,
        // ignore: prefer_initializing_formals
        _buildSnapshot = buildSnapshot,
        // ignore: prefer_initializing_formals
        _onCommand = onCommand,
        // ignore: prefer_initializing_formals
        _onClientsChanged = onClientsChanged,
        // ignore: prefer_initializing_formals
        _faviconLoader = faviconLoader;

  bool get isRunning => _httpServer != null;
  int? get port => _boundPort;
  String get pairingPin => _pairingPin;

  bool get hasConnectedClients =>
      _clientsById.values.any((c) => c.sockets.isNotEmpty);

  List<PairedCastClient> get pairedClients {
    final list = _clientsById.values.map((c) => c.toModel()).toList()
      ..sort((a, b) => b.pairedAt.compareTo(a.pairedAt));
    return list;
  }

  String _generateSixDigitPin() {
    final value = _secureRandom.nextInt(900000) + 100000;
    return value.toString();
  }

  String _generateRandomHex(int byteCount) {
    final sb = StringBuffer();
    for (var i = 0; i < byteCount; i++) {
      sb.write(_secureRandom.nextInt(256).toRadixString(16).padLeft(2, '0'));
    }
    return sb.toString();
  }

  Future<int> start({
    int preferredPort = defaultPreferredPort,
    InternetAddress? bindAddress,
  }) async {
    await stop();
    _pairingPin = _generateSixDigitPin();
    final address = bindAddress ?? InternetAddress.anyIPv4;

    HttpServer? bound;
    if (preferredPort == 0) {
      bound = await HttpServer.bind(address, 0);
    } else {
      for (var candidate = preferredPort;
          candidate < preferredPort + 5;
          candidate++) {
        try {
          bound = await HttpServer.bind(address, candidate);
          break;
        } on SocketException {
          continue;
        }
      }
      bound ??= await HttpServer.bind(address, 0);
    }

    _httpServer = bound;
    _boundPort = bound.port;
    bound.idleTimeout = const Duration(seconds: 30);
    bound.listen(
      _handleHttpRequest,
      onError: (_) {},
      cancelOnError: false,
    );
    return bound.port;
  }

  Future<void> stop() async {
    final server = _httpServer;
    _httpServer = null;
    _boundPort = null;

    final records = _clientsById.values.toList();
    _clientsById.clear();
    _clientsByToken.clear();
    _failedPinAttemptsByIp.clear();

    for (final record in records) {
      final sockets = record.sockets.toList();
      record.sockets.clear();
      for (final ws in sockets) {
        try {
          await ws.close(1001, 'server_stopped');
        } catch (_) {}
      }
    }

    if (server != null) {
      try {
        await server.close(force: true);
      } catch (_) {}
    }
    _onClientsChanged();
  }

  /// Generates a new 6-digit PIN and revokes all previously paired devices.
  Future<String> rotatePinAndRevokeAll() async {
    _pairingPin = _generateSixDigitPin();
    _failedPinAttemptsByIp.clear();
    final ids = _clientsById.keys.toList();
    for (final id in ids) {
      await revokeClient(id, notifyChange: false);
    }
    _onClientsChanged();
    return _pairingPin;
  }

  Future<void> revokeClient(String clientId, {bool notifyChange = true}) async {
    final record = _clientsById.remove(clientId);
    if (record == null) return;
    _clientsByToken.remove(record.token);
    final sockets = record.sockets.toList();
    record.sockets.clear();
    for (final ws in sockets) {
      try {
        ws.add(jsonEncode({'type': 'revoked'}));
        await ws.close(4001, 'revoked');
      } catch (_) {}
    }
    if (notifyChange) {
      _onClientsChanged();
    }
  }

  void broadcastMessage(Map<String, dynamic> envelope) {
    if (!hasConnectedClients) return;
    final encoded = jsonEncode(envelope);
    for (final record in _clientsById.values) {
      for (final ws in record.sockets.toList()) {
        try {
          ws.add(encoded);
        } catch (_) {
          record.sockets.remove(ws);
        }
      }
    }
  }

  void broadcastState([Map<String, dynamic>? snapshotOverride]) {
    if (!hasConnectedClients) return;
    final snapshot = snapshotOverride ?? _buildSnapshot();
    broadcastMessage({
      'type': 'state',
      'data': snapshot,
    });
  }

  void _applySecurityHeaders(HttpResponse response) {
    response.headers
      ..set('X-Content-Type-Options', 'nosniff')
      ..set('X-Frame-Options', 'DENY')
      ..set('Referrer-Policy', 'strict-origin-when-cross-origin')
      ..set('Cache-Control', 'no-store, no-cache, must-revalidate')
      ..set(
        'Content-Security-Policy',
        "default-src 'self'; style-src 'self' 'unsafe-inline'; script-src 'self' 'unsafe-inline' https://www.youtube.com https://s.ytimg.com https://*.ytimg.com; frame-src https://www.youtube.com https://www.youtube-nocookie.com; connect-src 'self' ws: wss: https://www.youtube.com https://www.youtube-nocookie.com; img-src 'self' data: https://i.ytimg.com https://*.ytimg.com;",
      );
  }

  bool _isIpRateLimited(String ip) {
    final now = DateTime.now();
    final attempts = _failedPinAttemptsByIp[ip];
    if (attempts == null) return false;
    attempts.removeWhere((t) => now.difference(t) > rateLimitWindow);
    if (attempts.isEmpty) {
      _failedPinAttemptsByIp.remove(ip);
      return false;
    }
    return attempts.length >= maxFailedPinAttempts;
  }

  void _recordFailedPinAttempt(String ip) {
    final now = DateTime.now();
    final list = _failedPinAttemptsByIp.putIfAbsent(ip, () => <DateTime>[])
      ..removeWhere((t) => now.difference(t) > rateLimitWindow)
      ..add(now);
    if (list.length > maxFailedPinAttempts * 2) {
      list.removeRange(0, list.length - maxFailedPinAttempts);
    }
  }

  Future<String?> _readBoundedBody(HttpRequest request) async {
    final builder = BytesBuilder(copy: false);
    await for (final chunk in request) {
      if (builder.length + chunk.length > maxRequestBodyBytes) {
        return null;
      }
      builder.add(chunk);
    }
    return utf8.decode(builder.takeBytes(), allowMalformed: true);
  }

  Future<void> _sendJson(
    HttpResponse response,
    int statusCode,
    Map<String, dynamic> body,
  ) async {
    _applySecurityHeaders(response);
    response.statusCode = statusCode;
    response.headers.contentType = ContentType.json;
    response.write(jsonEncode(body));
    await response.close();
  }

  Future<void> _handleHttpRequest(HttpRequest request) async {
    final remoteAddr = request.connectionInfo?.remoteAddress;
    if (remoteAddr == null ||
        !LocalCastSecurity.isAllowedLanAddress(remoteAddr)) {
      request.response.statusCode = HttpStatus.forbidden;
      await request.response.close();
      return;
    }

    final origin = request.headers.value('origin');
    final host = request.headers.value('host');
    if (!LocalCastSecurity.isAllowedSameHostOrigin(origin, host)) {
      await _sendJson(
        request.response,
        HttpStatus.forbidden,
        {'error': 'forbidden_origin'},
      );
      return;
    }

    final path = request.uri.path;
    final method = request.method.toUpperCase();

    if (method == 'GET' && (path == '/' || path == '/index.html')) {
      _applySecurityHeaders(request.response);
      request.response.statusCode = HttpStatus.ok;
      request.response.headers.contentType = ContentType.html;
      request.response.write(_htmlBuilder());
      await request.response.close();
      return;
    }

    if (method == 'GET' && path == '/youtube.css') {
      _applySecurityHeaders(request.response);
      request.response.statusCode = HttpStatus.ok;
      request.response.headers.contentType =
          ContentType('text', 'css', charset: 'utf-8');
      request.response.write(buildLocalCastYoutubeCss());
      await request.response.close();
      return;
    }

    if (method == 'GET' && path == '/youtube.js') {
      _applySecurityHeaders(request.response);
      request.response.statusCode = HttpStatus.ok;
      request.response.headers.contentType =
          ContentType('application', 'javascript', charset: 'utf-8');
      request.response.write(buildLocalCastYoutubeJs());
      await request.response.close();
      return;
    }

    if (method == 'GET' && (path == '/favicon.png' || path == '/favicon.ico')) {
      if (!_faviconLoaded) {
        _faviconLoaded = true;
        try {
          _cachedFavicon = await _faviconLoader?.call();
        } catch (_) {
          _cachedFavicon = null;
        }
      }
      final bytes = _cachedFavicon;
      if (bytes != null && bytes.isNotEmpty) {
        _applySecurityHeaders(request.response);
        request.response.headers.set('Cache-Control', 'public, max-age=3600');
        request.response.statusCode = HttpStatus.ok;
        request.response.headers.contentType = ContentType('image', 'png');
        request.response.add(bytes);
        await request.response.close();
        return;
      }
    }

    if (method == 'POST' && path == '/api/pair') {
      await _handlePairRequest(request, remoteAddr.address);
      return;
    }

    if (method == 'GET' && path == '/ws') {
      await _handleWebSocketUpgrade(request, remoteAddr.address);
      return;
    }

    await _sendJson(
      request.response,
      HttpStatus.notFound,
      {'error': 'not_found'},
    );
  }

  Future<void> _handlePairRequest(HttpRequest request, String remoteIp) async {
    if (_isIpRateLimited(remoteIp)) {
      await _sendJson(
        request.response,
        HttpStatus.tooManyRequests,
        {'error': 'rate_limited'},
      );
      return;
    }

    final rawBody = await _readBoundedBody(request);
    if (rawBody == null) {
      await _sendJson(
        request.response,
        HttpStatus.requestEntityTooLarge,
        {'error': 'payload_too_large'},
      );
      return;
    }

    Map<String, dynamic> decoded;
    try {
      final parsed = jsonDecode(rawBody);
      if (parsed is! Map) throw const FormatException('Not an object');
      decoded = Map<String, dynamic>.from(parsed);
    } catch (_) {
      await _sendJson(
        request.response,
        HttpStatus.badRequest,
        {'error': 'invalid_json'},
      );
      return;
    }

    final submittedPin = (decoded['pin']?.toString() ?? '').trim();
    if (_pairingPin.isEmpty ||
        !LocalCastSecurity.constantTimeEquals(submittedPin, _pairingPin)) {
      _recordFailedPinAttempt(remoteIp);
      await _sendJson(
        request.response,
        HttpStatus.unauthorized,
        {'error': 'invalid_pin'},
      );
      return;
    }

    _failedPinAttemptsByIp.remove(remoteIp);
    final rawName = (decoded['deviceName']?.toString() ?? '').trim();
    final safeName = rawName.isEmpty
        ? 'Web Browser'
        : (rawName.length > 40 ? rawName.substring(0, 40) : rawName);

    final clientId = _generateRandomHex(8);
    final token = _generateRandomHex(32);
    final record = _PairedClientRecord(
      id: clientId,
      token: token,
      deviceName: safeName,
      remoteIp: remoteIp,
      pairedAt: DateTime.now(),
    );
    _clientsById[clientId] = record;
    _clientsByToken[token] = record;
    _onClientsChanged();

    await _sendJson(
      request.response,
      HttpStatus.ok,
      {
        'clientId': clientId,
        'token': token,
        'deviceName': safeName,
      },
    );
  }

  Future<void> _handleWebSocketUpgrade(
    HttpRequest request,
    String remoteIp,
  ) async {
    final token = (request.uri.queryParameters['token'] ?? '').trim();
    final record = _clientsByToken[token];
    if (token.isEmpty ||
        record == null ||
        !LocalCastSecurity.constantTimeEquals(token, record.token)) {
      await _sendJson(
        request.response,
        HttpStatus.unauthorized,
        {'error': 'unauthorized'},
      );
      return;
    }

    if (!WebSocketTransformer.isUpgradeRequest(request)) {
      await _sendJson(
        request.response,
        HttpStatus.badRequest,
        {'error': 'upgrade_required'},
      );
      return;
    }

    WebSocket ws;
    try {
      ws = await WebSocketTransformer.upgrade(request);
    } catch (_) {
      return;
    }

    ws.pingInterval = const Duration(seconds: 15);
    record.remoteIp = remoteIp;
    record.sockets.add(ws);
    _onClientsChanged();

    // Send immediate authoritative state snapshot upon connection.
    try {
      ws.add(
        jsonEncode({
          'type': 'state',
          'data': _buildSnapshot(),
        }),
      );
    } catch (_) {}

    ws.listen(
      (dynamic rawMessage) async {
        if (rawMessage is! String || rawMessage.length > maxRequestBodyBytes) {
          return;
        }
        Map<String, dynamic> msg;
        try {
          final parsed = jsonDecode(rawMessage);
          if (parsed is! Map) return;
          msg = Map<String, dynamic>.from(parsed);
        } catch (_) {
          return;
        }

        final type = msg['type']?.toString() ?? '';
        if (type == 'ping') {
          try {
            ws.add(
              jsonEncode({
                'type': 'pong',
                'serverTimeMs': DateTime.now().millisecondsSinceEpoch,
              }),
            );
          } catch (_) {}
          return;
        }

        if (type == 'request_sync') {
          try {
            ws.add(
              jsonEncode({
                'type': 'state',
                'data': _buildSnapshot(),
              }),
            );
          } catch (_) {}
          return;
        }

        if (type == 'command') {
          final action = msg['action']?.toString() ?? '';
          if (action.isEmpty) return;
          final rawPayload = msg['payload'];
          final payload = rawPayload is Map
              ? Map<String, dynamic>.from(rawPayload)
              : const <String, dynamic>{};
          final feedback = await _onCommand(record.id, action, payload);
          if (feedback != null && feedback.toast != null) {
            try {
              ws.add(
                jsonEncode({
                  'type': 'toast',
                  'message': feedback.toast,
                  'isError': feedback.isError,
                }),
              );
            } catch (_) {}
          }
          broadcastState();
        }
      },
      onDone: () {
        record.sockets.remove(ws);
        _onClientsChanged();
      },
      onError: (_) {
        record.sockets.remove(ws);
        _onClientsChanged();
      },
      cancelOnError: true,
    );
  }
}
