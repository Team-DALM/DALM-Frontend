import 'dart:io';

import 'package:dalm/app/theme/dalm_theme.dart';
import 'package:dalm/features/photo/data/providers/photo_analysis_providers.dart';
import 'package:dalm/features/photo/data/repositories/pending_photo_analysis_repository.dart';
import 'package:dalm/features/photo/presentation/views/photo_analysis_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final imageData = await rootBundle.load(
    'assets/images/onboarding_bus_1.png',
  );

  final imageFile = File(
    '${Directory.systemTemp.path}/dalm_photo_analysis_preview.png',
  );

  await imageFile.writeAsBytes(
    imageData.buffer.asUint8List(),
    flush: true,
  );

  runApp(
    ProviderScope(
      overrides: [
        photoAnalysisRepositoryProvider.overrideWithValue(
          const PendingPhotoAnalysisRepository(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: DalmTheme.light,
        home: PhotoAnalysisScreen(
          imagePath: imageFile.path,
          photoId: 'preview-photo-id',
          deleteImageOnDispose: false,
        ),
      ),
    ),
  );
}