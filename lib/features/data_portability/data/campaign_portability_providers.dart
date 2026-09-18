import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database_provider.dart';
import 'campaign_portability_service.dart';

final campaignPortabilityServiceProvider = Provider<CampaignPortabilityService>(
  (ref) {
    return CampaignPortabilityService(ref.watch(appDatabaseProvider));
  },
);
