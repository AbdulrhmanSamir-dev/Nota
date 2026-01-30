import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:http/http.dart' as http;

class CloudinaryService {
  static const String cloudName = 'dgjgmhuya';
  static const String uploadPreset = 'ml_default';

  static Future<String?> uploadImage(File imageFile) async {
    try {
      final uri = Uri.parse(
        'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
      );

      final request =
          http.MultipartRequest('POST', uri)
            ..fields['upload_preset'] = uploadPreset
            ..files.add(
              await http.MultipartFile.fromPath('file', imageFile.path),
            );
      final response = await request.send();

      if(response.statusCode == 200){
        final res = await http.Response.fromStream(response);
        final data = jsonDecode(res.body);
        return data['secure_url'];
      }else{
        print('Upload failed: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      log('Error uploading image: $e');
      return null;
    }
  }
}
