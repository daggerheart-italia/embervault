import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database_provider.dart';
import 'publishing_service.dart';

final publishingServiceProvider = Provider(
  (ref) => PublishingService(ref.watch(appDatabaseProvider)),
);
