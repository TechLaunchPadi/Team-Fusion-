import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class TranscriptionService {
  final Dio _dio = Dio();
  static const String _baseUrl =
      'https://api.deepgram.com/v1/listen?model=nova-3&smart_format=true';

  Future<String> transcribeAudio(String filePath) async {
    try {
      final apiKey = dotenv.env['DEEPGRAM_API_KEY'];

      if (apiKey == null || apiKey.isEmpty) {
        throw Exception('Deepgram API key not found in .env file');
      }

      final file = File(filePath);
      if (!await file.exists()) {
        throw Exception('Audio file not found: $filePath');
      }

      // Read file as bytes for binary upload
      final fileBytes = await file.readAsBytes();

      // Make API request with binary data
      final response = await _dio.post(
        _baseUrl,
        data: fileBytes,
        options: Options(
          headers: {
            'Authorization': 'Token $apiKey',
            'Content-Type': 'audio/m4a',
          },
          validateStatus: (status) => status! < 500,
        ),
      );

      if (response.statusCode == 200) {
        // Parse Deepgram's nested JSON response
        final results = response.data['results'];
        if (results != null &&
            results['channels'] != null &&
            results['channels'].isNotEmpty) {
          final alternatives = results['channels'][0]['alternatives'];
          if (alternatives != null && alternatives.isNotEmpty) {
            final transcription = alternatives[0]['transcript'] as String;
            return transcription.trim();
          }
        }
        throw Exception('No transcription found in response');
      } else {
        throw Exception(
          'Transcription failed: ${response.statusCode} - ${response.data}',
        );
      }
    } on DioException catch (e) {
      if (e.response != null) {
        throw Exception(
          'API Error: ${e.response?.statusCode} - ${e.response?.data}',
        );
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      throw Exception('Transcription error: $e');
    }
  }

  void dispose() {
    _dio.close();
  }
}
