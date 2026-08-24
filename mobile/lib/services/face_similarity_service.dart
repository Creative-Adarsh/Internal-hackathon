import 'dart:async';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FaceSimilarityResult {
  const FaceSimilarityResult({
    required this.similarity,
    required this.isOffline,
  });

  final double similarity;
  final bool isOffline;
}

class FaceSimilarityService {
  FaceSimilarityService._()
    : _dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: requestTimeout,
          sendTimeout: requestTimeout,
          receiveTimeout: requestTimeout,
        ),
      );

  static final FaceSimilarityService instance = FaceSimilarityService._();

  /// Override for a physical phone with:
  /// `--dart-define=FACE_SIMILARITY_BASE_URL=http://computer-ip:8000`
  static const String baseUrl = String.fromEnvironment(
    'FACE_SIMILARITY_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );
  static const Duration requestTimeout = Duration(seconds: 4);
  static const double _demoFallbackScore = 87;
  static const String _cachePrefix = 'face_similarity_score_v1';

  final Dio _dio;

  Future<FaceSimilarityResult> compareWithFallback({
    required String missingCaseId,
    required String foundCaseId,
    required String? missingPhoto,
    required String? foundPhoto,
  }) async {
    final cacheKey = '$_cachePrefix:$missingCaseId:$foundCaseId';
    var cachedScore = _demoFallbackScore;
    SharedPreferences? preferences;

    try {
      preferences = await SharedPreferences.getInstance();
      cachedScore = preferences.getDouble(cacheKey) ?? cachedScore;
    } catch (_) {
      // The built-in demo score remains available if local storage is unavailable.
    }

    try {
      if (missingPhoto == null ||
          missingPhoto.trim().isEmpty ||
          foundPhoto == null ||
          foundPhoto.trim().isEmpty) {
        throw StateError(
          'Both case photos are required for a live comparison.',
        );
      }

      final similarity = await _compare(
        missingPhoto.trim(),
        foundPhoto.trim(),
      ).timeout(requestTimeout);

      try {
        await preferences?.setDouble(cacheKey, similarity);
      } catch (_) {
        // A successful live result is still valid if caching fails.
      }

      return FaceSimilarityResult(similarity: similarity, isOffline: false);
    } catch (_) {
      return FaceSimilarityResult(similarity: cachedScore, isOffline: true);
    }
  }

  Future<double> _compare(String missingPhoto, String foundPhoto) async {
    final files = await Future.wait([
      _multipartPhoto('image1', missingPhoto),
      _multipartPhoto('image2', foundPhoto),
    ]);
    final response = await _dio.post<Object?>(
      '/compare',
      data: FormData.fromMap({'image1': files[0], 'image2': files[1]}),
    );

    final data = response.data;
    if (data is! Map || data['similarity'] is! num) {
      throw const FormatException('Invalid face-similarity response.');
    }
    return (data['similarity'] as num).toDouble().clamp(0, 100).toDouble();
  }

  Future<MultipartFile> _multipartPhoto(String field, String source) async {
    final uri = Uri.tryParse(source);
    final isRemote =
        uri != null &&
        (uri.scheme.toLowerCase() == 'http' ||
            uri.scheme.toLowerCase() == 'https');
    final mediaType =
        MultipartFile.lookupMediaType(source) ?? DioMediaType('image', 'jpeg');

    if (isRemote) {
      final response = await _dio.get<List<int>>(
        source,
        options: Options(responseType: ResponseType.bytes),
      );
      final bytes = response.data;
      if (bytes == null || bytes.isEmpty) {
        throw StateError('$field photo is empty.');
      }
      final filename = uri.pathSegments.isEmpty
          ? '$field.jpg'
          : uri.pathSegments.last;
      return MultipartFile.fromBytes(
        bytes,
        filename: filename,
        contentType: mediaType,
      );
    }

    final localPath = uri?.scheme == 'file' ? uri!.toFilePath() : source;
    return MultipartFile.fromFile(
      localPath,
      filename: localPath.split(RegExp(r'[/\\]')).last,
      contentType: mediaType,
    );
  }
}
