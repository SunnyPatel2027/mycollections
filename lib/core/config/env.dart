import 'dart:io';

class Env {
  static const bucket = 'mycollections-images';

  static String endpointBase({String? overrideIp}) {
    if (overrideIp != null && overrideIp.isNotEmpty) {
      return 'http://$overrideIp:4566';
    }
    if (Platform.isAndroid) return 'http://10.0.2.2:4566';
    return 'http://localhost:4566';
  }
}
