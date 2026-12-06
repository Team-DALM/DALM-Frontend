import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../../domain/repositories/postcard_repository.dart';
import '../datasources/postcard_remote_data_source.dart';
import '../repositories/postcard_repository_impl.dart';

final postcardRemoteDataSourceProvider = Provider<PostcardRemoteDataSource>((
  ref,
) {
  return DioPostcardRemoteDataSource(ref.watch(dioProvider));
});

final postcardRepositoryProvider = Provider<PostcardRepository>((ref) {
  return PostcardRepositoryImpl(ref.watch(postcardRemoteDataSourceProvider));
});
