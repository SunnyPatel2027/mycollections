import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

class S3LocalstackService {
  final String endpointBase;
  final String bucket;
  const S3LocalstackService({required this.endpointBase, required this.bucket});

  /// Uploads a file to LocalStack S3 using HTTP PUT.
  Future<String?> uploadFile(File file, {required String keyPrefix}) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final key = '$keyPrefix/${timestamp}_${p.basename(file.path)}';
    final uri = Uri.parse('$endpointBase/$bucket/$key');

    final bytes = await file.readAsBytes();

    final response = await http.put(
      uri,
      headers: {'Content-Type': 'image/jpeg'},
      body: bytes,
    );

    if (response.statusCode == 200) {
      return uri.toString();
    } else {
      // ignore: avoid_print
      print(
        'Localstack upload failed: ${response.statusCode} ${response.body}',
      );
      return null;
    }
  }
}
