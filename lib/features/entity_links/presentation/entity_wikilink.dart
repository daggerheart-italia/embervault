import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../notes/data/note_providers.dart';
import '../data/entity_link_providers.dart';
import '../domain/entity_link.dart';
import 'entity_type_display.dart';

Future<void> openCampaignWikilink(
  BuildContext context,
  WidgetRef ref,
  String campaignId,
  String title, {
  Future<void> Function()? beforeOpen,
}) async {
  final lookup = ref.read(entityLookupRepositoryProvider);
  final notes = ref.read(noteRepositoryProvider);
  var target = await lookup.findByTitle(campaignId, title);
  if (target == null) {
    final note = await notes.create(campaignId: campaignId, title: title);
    target = EntityRef('note', note.id);
  }
  await beforeOpen?.call();
  final data = await lookup.lookup(target.type, target.id);
  final route = entityTypeRoute(
    target.type,
    target.id,
    data?.campaignId ?? campaignId,
  );
  if (context.mounted && route != null) {
    final router = GoRouter.of(context);
    if (router.state.uri.toString() != route) router.push(route);
  }
}
