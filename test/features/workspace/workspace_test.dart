import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:embervault/core/core_providers.dart';
import 'package:embervault/core/storage/local_settings_store.dart';
import 'package:embervault/features/workspace/domain/workspace_layout.dart';
import 'package:embervault/features/workspace/presentation/workspace_controller.dart';
import '../../test_utils/fake_local_settings_store.dart';

void main() {
  test(
    'tabs, three panes, ratios, folders and recents survive restart per campaign',
    () async {
      final settings = FakeLocalSettingsStore();
      ProviderContainer create() => ProviderContainer(
        overrides: [localSettingsStoreProvider.overrideWithValue(settings)],
      );
      final first = create();
      final provider = workspaceControllerProvider('a');
      final subscription = first.listen(provider, (_, _) {});
      final controller = first.read(provider.notifier);
      await controller.open('/campaigns/a/notes/n1', 'One');
      await controller.open('/campaigns/a/notes/n2', 'Two', beside: true);
      await controller.open('/campaigns/a/notes/n3', 'Three', beside: true);
      controller.resize(0, 60, 1000);
      await controller.save();
      await controller.putFolder(
        const WorkspaceFolder(id: 'f1', name: 'Scenes'),
      );
      await controller.putFolder(
        const WorkspaceFolder(id: 'f2', name: 'Act one', parentId: 'f1'),
      );
      await controller.fileItems({'note:n1', 'note:n2'}, 'f2');
      await controller.rememberCreation('note');
      final before = first.read(provider).toJson();
      subscription.close();
      first.dispose();
      final second = create();
      addTearDown(second.dispose);
      final keep = second.listen(provider, (_, _) {});
      addTearDown(keep.close);
      expect(second.read(provider).toJson(), before);
      expect(second.read(provider).panels, hasLength(3));
      expect(second.read(workspaceControllerProvider('b')).tabs, hasLength(1));
      expect(second.read(workspaceControllerProvider('b')).folders, isEmpty);
      final other = second.read(provider.notifier);
      expect(
        () => other.putFolder(
          const WorkspaceFolder(id: 'f1', name: 'Cycle', parentId: 'f2'),
        ),
        throwsArgumentError,
      );
      await other.deleteFolder('f1');
      expect(second.read(provider).folders.single.parentId, isNull);
      expect(second.read(provider).filing['note:n1'], 'f2');
      await other.deleteFolder('f2');
      expect(second.read(provider).filing, isEmpty);
      expect(second.read(provider).tabs.length, 4);
    },
  );
  test('restoration rejects foreign routes and repairs invalid sizes', () {
    final layout = WorkspaceLayout.restore('a', {
      'tabs': [
        {'id': 'outside', 'location': '/campaigns/b/notes/private'},
        {'id': 'one', 'location': '/campaigns/a/notes/n1'},
        {'id': 'two', 'location': '/campaigns/a/notes/n2'},
      ],
      'panels': ['one', 'two'],
      'fractions': [-1, 0],
      'activePanel': 99,
    });
    expect(layout.tabs.map((t) => t.id), ['one', 'two']);
    expect(layout.fractions, [0.5, 0.5]);
    expect(layout.activePanel, 1);
    expect(
      WorkspaceLayout.acceptsLocation('a', 'https://example.com/campaigns/a'),
      isFalse,
    );
    expect(
      WorkspaceLayout.acceptsLocation('a', '/campaigns/a/workspace'),
      isFalse,
    );
  });
  test(
    'concurrent settings saves are serialized and remain valid JSON',
    () async {
      final dir = await Directory.systemTemp.createTemp('embervault-settings-');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/settings.json');
      final store = await LocalSettingsStore.load(settingsFile: file);
      await Future.wait([for (var i = 0; i < 30; i++) store.set('key$i', i)]);
      final saved = jsonDecode(await file.readAsString()) as Map;
      expect(saved.length, 30);
      expect(saved['key29'], 29);
      expect(await File('${file.path}.tmp').exists(), isFalse);
    },
  );
}
