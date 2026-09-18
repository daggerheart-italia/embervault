import 'package:embervault/features/sync/data/local_only_sync_service.dart';
import 'package:embervault/features/sync/domain/sync_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('always reports localOnly', () async {
    final service = LocalOnlySyncService();
    expect(await service.watchStatus().first, SyncStatus.localOnly);
  });

  test('connect throws — there is no backend to connect to', () {
    final service = LocalOnlySyncService();
    expect(service.connect, throwsUnsupportedError);
  });
}
