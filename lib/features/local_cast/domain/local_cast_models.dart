import 'dart:io';

class PairedCastClient {
  final String id;
  final String deviceName;
  final String remoteIp;
  final DateTime pairedAt;
  final bool isConnected;

  const PairedCastClient({
    required this.id,
    required this.deviceName,
    required this.remoteIp,
    required this.pairedAt,
    required this.isConnected,
  });

  PairedCastClient copyWith({
    String? deviceName,
    String? remoteIp,
    bool? isConnected,
  }) {
    return PairedCastClient(
      id: id,
      deviceName: deviceName ?? this.deviceName,
      remoteIp: remoteIp ?? this.remoteIp,
      pairedAt: pairedAt,
      isConnected: isConnected ?? this.isConnected,
    );
  }
}

class LocalCastState {
  final bool isRunning;
  final bool isStarting;
  final String? localIp;
  final int? port;
  final String? pairingPin;
  final List<PairedCastClient> pairedClients;
  final String? errorMessage;

  const LocalCastState({
    this.isRunning = false,
    this.isStarting = false,
    this.localIp,
    this.port,
    this.pairingPin,
    this.pairedClients = const [],
    this.errorMessage,
  });

  int get connectedCount =>
      pairedClients.where((c) => c.isConnected).length;

  String? get serverUrl {
    if (!isRunning || localIp == null || port == null) return null;
    return 'http://$localIp:$port';
  }

  LocalCastState copyWith({
    bool? isRunning,
    bool? isStarting,
    String? localIp,
    bool clearLocalIp = false,
    int? port,
    bool clearPort = false,
    String? pairingPin,
    bool clearPin = false,
    List<PairedCastClient>? pairedClients,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LocalCastState(
      isRunning: isRunning ?? this.isRunning,
      isStarting: isStarting ?? this.isStarting,
      localIp: clearLocalIp ? null : (localIp ?? this.localIp),
      port: clearPort ? null : (port ?? this.port),
      pairingPin: clearPin ? null : (pairingPin ?? this.pairingPin),
      pairedClients: pairedClients ?? this.pairedClients,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class LocalCastSecurity {
  const LocalCastSecurity._();

  /// Strictly restricts access to loopback and private local-network addresses
  /// (RFC 1918 IPv4, link-local, IPv6 ULA/link-local, and IPv4-mapped IPv6).
  static bool isAllowedLanAddress(InternetAddress address) {
    if (address.isLoopback || address.isLinkLocal) return true;

    final raw = address.address.toLowerCase();
    if (address.type == InternetAddressType.IPv6) {
      if (raw == '::1') return true;
      // Unique local IPv6 (fc00::/7 -> fc.. or fd..)
      if (raw.startsWith('fc') || raw.startsWith('fd')) return true;
      // IPv4-mapped IPv6 (e.g. ::ffff:192.168.1.25)
      const mappedPrefix = '::ffff:';
      if (raw.startsWith(mappedPrefix)) {
        final ipv4Part = raw.substring(mappedPrefix.length);
        final parsed = InternetAddress.tryParse(ipv4Part);
        if (parsed != null && parsed.type == InternetAddressType.IPv4) {
          return _isPrivateIpv4(parsed.rawAddress);
        }
      }
      return false;
    }

    if (address.type == InternetAddressType.IPv4) {
      return _isPrivateIpv4(address.rawAddress);
    }
    return false;
  }

  static bool _isPrivateIpv4(List<int> octets) {
    if (octets.length != 4) return false;
    final a = octets[0];
    final b = octets[1];
    // 127.0.0.0/8 (loopback)
    if (a == 127) return true;
    // 10.0.0.0/8
    if (a == 10) return true;
    // 172.16.0.0/12 (172.16.x.x - 172.31.x.x)
    if (a == 172 && b >= 16 && b <= 31) return true;
    // 192.168.0.0/16
    if (a == 192 && b == 168) return true;
    // 169.254.0.0/16 (link-local)
    if (a == 169 && b == 254) return true;
    return false;
  }

  /// Validates browser `Origin` against the `Host` header to block Cross-Site
  /// WebSocket Hijacking (CSWSH) and cross-origin pairing attempts.
  static bool isAllowedSameHostOrigin(String? originHeader, String? hostHeader) {
    if (originHeader == null || originHeader.isEmpty) {
      return true;
    }
    if (hostHeader == null || hostHeader.isEmpty) {
      return false;
    }
    final uri = Uri.tryParse(originHeader);
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
      return false;
    }
    final originHostPort =
        uri.hasPort ? '${uri.host}:${uri.port}' : uri.host;
    return originHostPort.toLowerCase() == hostHeader.trim().toLowerCase();
  }

  /// Constant-time string comparison for PIN and token verification.
  static bool constantTimeEquals(String a, String b) {
    final aUnits = a.codeUnits;
    final bUnits = b.codeUnits;
    var diff = aUnits.length ^ bUnits.length;
    final len = aUnits.length < bUnits.length ? aUnits.length : bUnits.length;
    for (var i = 0; i < len; i++) {
      diff |= aUnits[i] ^ bUnits[i];
    }
    return diff == 0;
  }

  /// Discovers the best local Wi-Fi / LAN IPv4 address on the device.
  static Future<String?> detectLocalLanIp() async {
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLoopback: false,
      );
      String? fallbackPrivate;
      for (final iface in interfaces) {
        final lowerName = iface.name.toLowerCase();
        // Skip common cellular / VPN / virtual tunnel interfaces
        if (lowerName.startsWith('rmnet') ||
            lowerName.startsWith('pdp') ||
            lowerName.startsWith('tun') ||
            lowerName.startsWith('tap') ||
            lowerName.startsWith('ccmni')) {
          continue;
        }
        for (final addr in iface.addresses) {
          if (!isAllowedLanAddress(addr)) continue;
          final ip = addr.address;
          if (ip.startsWith('192.168.')) {
            return ip;
          }
          fallbackPrivate ??= ip;
        }
      }
      return fallbackPrivate;
    } catch (_) {
      return null;
    }
  }
}
