import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart';

import '../../../data/db/app_database.dart';
import '../../notes/domain/wikilink.dart';
import '../../world/domain/world_metadata.dart';
import '../domain/markdown_html.dart';

/// Localised words used in the exported files.
typedef PublishLabels = ({
  String lang,
  String notes,
  String npcs,
  String places,
  String factions,
  String all,
  String search,
});

enum _Kind { note, npc, place, faction }

class _Page {
  _Page(this.kind, this.id, this.title, this.body, this.updatedAt);
  final _Kind kind;
  final String id, title, body;
  final DateTime updatedAt;

  String get base {
    final slug = title
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    final short = id.length > 8 ? id.substring(0, 8) : id;
    final name = slug.isEmpty ? 'untitled' : slug;
    return '${kind.name}-${name.length > 40 ? name.substring(0, 40) : name}-$short';
  }
}

/// Builds the publishable outputs of a campaign: a Markdown folder and a
/// read-only HTML wiki, both as zip bytes (ADR-016).
///
/// Only notes and world entries that are neither trashed nor GM-only are
/// published. A wikilink to something that exists but is not published is
/// replaced by `[…]`, so a hidden page's title cannot leak through a visible
/// page. `.dhcampaign` is a full GM backup and is deliberately not filtered.
class PublishingService {
  PublishingService(this._db);
  final AppDatabase _db;

  static const _hidden = '[…]';

  Future<Uint8List> exportMarkdown(
    String campaignId,
    PublishLabels labels,
  ) async {
    final data = await _load(campaignId);
    final byTitle = data.byTitle;
    String link(String title) {
      final target = byTitle[title.trim().toLowerCase()];
      if (target == null) return title;
      return target.page == null
          ? _hidden
          : '[${target.page!.title}](${target.page!.base}.md)';
    }

    final archive = Archive();
    void add(String name, String text) {
      final bytes = utf8.encode(text);
      archive.addFile(ArchiveFile(name, bytes.length, bytes));
    }

    final index = StringBuffer('# ${data.name}\n');
    for (final (kind, heading) in _sections(labels)) {
      final pages = data.pages.where((p) => p.kind == kind).toList();
      if (pages.isEmpty) continue;
      index.write('\n## $heading\n\n');
      for (final p in pages) {
        index.writeln('- [${p.title}](${p.base}.md)');
        final body = p.body.replaceAllMapped(
          wikilinkPattern,
          (m) => link(m.group(1)!),
        );
        add('${p.base}.md', '# ${p.title}\n\n$body\n');
      }
    }
    add('README.md', index.toString());
    return Uint8List.fromList(ZipEncoder().encode(archive));
  }

  Future<Uint8List> exportHtmlWiki(
    String campaignId,
    PublishLabels labels,
  ) async {
    final data = await _load(campaignId);
    String link(String title) {
      final target = data.byTitle[title.trim().toLowerCase()];
      if (target == null) return escapeHtml(title);
      final page = target.page;
      return page == null
          ? _hidden
          : '<a href="${page.base}.html">${escapeHtml(page.title)}</a>';
    }

    final archive = Archive();
    void add(String name, String text) {
      final bytes = utf8.encode(text);
      archive.addFile(ArchiveFile(name, bytes.length, bytes));
    }

    final cards = StringBuffer();
    for (final p in data.pages) {
      final text = '${p.title} ${p.body}'.toLowerCase();
      cards.writeln(
        '<a class="card" href="${p.base}.html" data-kind="${p.kind.name}" '
        'data-text="${escapeHtml(text.length > 2000 ? text.substring(0, 2000) : text)}">'
        '<small>${escapeHtml(_label(p.kind, labels))}</small>'
        '<strong>${escapeHtml(p.title)}</strong></a>',
      );
      add(
        '${p.base}.html',
        _page(
          labels.lang,
          p.title,
          '<p><a href="index.html">&larr; ${escapeHtml(data.name)}</a></p>'
          '<h1>${escapeHtml(p.title)}</h1>${markdownToHtml(p.body, link)}',
        ),
      );
    }
    final filters = StringBuffer(
      '<button data-filter="all">${escapeHtml(labels.all)}</button>',
    );
    for (final (kind, heading) in _sections(labels)) {
      if (data.pages.any((p) => p.kind == kind)) {
        filters.write(
          '<button data-filter="${kind.name}">${escapeHtml(heading)}</button>',
        );
      }
    }
    add(
      'index.html',
      _page(
        labels.lang,
        data.name,
        '<header><h1>${escapeHtml(data.name)}</h1>'
        '<input id="q" type="search" placeholder="${escapeHtml(labels.search)}" '
        'aria-label="${escapeHtml(labels.search)}"></header>'
        '<nav>$filters</nav><main class="grid">$cards</main>$_script',
      ),
    );
    return Uint8List.fromList(ZipEncoder().encode(archive));
  }

  List<(_Kind, String)> _sections(PublishLabels l) => [
    (_Kind.note, l.notes),
    (_Kind.npc, l.npcs),
    (_Kind.place, l.places),
    (_Kind.faction, l.factions),
  ];

  String _label(_Kind kind, PublishLabels l) =>
      _sections(l).firstWhere((s) => s.$1 == kind).$2;

  Future<({String name, List<_Page> pages, Map<String, _Target> byTitle})>
  _load(String campaignId) async {
    final campaign = await (_db.select(
      _db.campaigns,
    )..where((t) => t.id.equals(campaignId))).getSingle();
    final notes =
        await (_db.select(_db.notes)
              ..where((t) => t.campaignId.equals(campaignId))
              ..orderBy([(t) => OrderingTerm.asc(t.title)]))
            .get();
    final entries =
        await (_db.select(_db.worldEntries)
              ..where((t) => t.campaignId.equals(campaignId))
              ..orderBy([(t) => OrderingTerm.asc(t.name)]))
            .get();

    final pages = <_Page>[];
    final byTitle = <String, _Target>{};
    void register(String title, _Page? page) {
      // Notes are registered first and win a title clash, like wikilink lookup.
      byTitle.putIfAbsent(title.trim().toLowerCase(), () => _Target(page));
    }

    for (final n in notes) {
      final publish = n.deletedAt == null && !n.gmOnly;
      final page = publish
          ? _Page(_Kind.note, n.id, n.title, n.contentMarkdown, n.updatedAt)
          : null;
      if (page != null) pages.add(page);
      register(n.title, page);
    }
    for (final e in entries) {
      final publish = e.deletedAt == null && !e.gmOnly;
      final page = publish
          ? _Page(_kindOf(e.kind), e.id, e.name, _worldBody(e), e.updatedAt)
          : null;
      if (page != null) pages.add(page);
      register(e.name, page);
    }
    return (name: campaign.name, pages: pages, byTitle: byTitle);
  }

  _Kind _kindOf(String kind) => switch (kind) {
    'npc' => _Kind.npc,
    'place' => _Kind.place,
    _ => _Kind.faction,
  };

  String _worldBody(WorldEntryRow e) {
    final b = StringBuffer(e.description);
    for (final p in decodeWorldProperties(e.propertiesJson)) {
      b.write('\n- ${p.name}: ${p.value}');
    }
    for (final block in decodeWorldBlocks(e.blocksJson)) {
      b.write('\n\n## ${block.title}\n\n${block.content}');
    }
    return b.toString();
  }

  String _page(String lang, String title, String body) =>
      '<!doctype html><html lang="${escapeHtml(lang)}"><head><meta charset="utf-8">'
      '<meta name="viewport" content="width=device-width,initial-scale=1">'
      '<title>${escapeHtml(title)}</title><style>$_css</style></head>'
      '<body>$body</body></html>';

  static const _css = '''
:root{color-scheme:light dark;--bg:#faf6ee;--fg:#2a2620;--card:#fffdf8;--line:#d8cfbd;--accent:#b8651b}
@media(prefers-color-scheme:dark){:root{--bg:#10151f;--fg:#ece6d8;--card:#1a2130;--line:#33405a;--accent:#f0a24c}}
body{margin:0 auto;max-width:960px;padding:24px;background:var(--bg);color:var(--fg);font:16px/1.6 system-ui,sans-serif}
a{color:var(--accent)}h1{margin:.2em 0}
header{padding:24px;border-radius:20px;background:var(--card);border:1px solid var(--line);margin-bottom:16px}
input{width:100%;box-sizing:border-box;padding:10px 14px;border-radius:12px;border:1px solid var(--line);background:var(--bg);color:inherit;font:inherit}
nav{display:flex;gap:8px;flex-wrap:wrap;margin-bottom:16px}
button{padding:6px 14px;border-radius:999px;border:1px solid var(--line);background:var(--card);color:inherit;font:inherit;cursor:pointer}
.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(200px,1fr));gap:12px}
.card{display:block;padding:14px;border-radius:16px;border:1px solid var(--line);background:var(--card);color:inherit;text-decoration:none}
.card[hidden]{display:none}.card small{display:block;color:var(--accent)}
''';

  static const _script = '''<script>
const q=document.getElementById('q'),cards=[...document.querySelectorAll('.card')];let kind='all';
function apply(){const t=q.value.toLowerCase();cards.forEach(c=>{c.hidden=!((kind==='all'||c.dataset.kind===kind)&&c.dataset.text.includes(t))})}
q.addEventListener('input',apply);
document.querySelectorAll('[data-filter]').forEach(b=>b.addEventListener('click',()=>{kind=b.dataset.filter;apply()}));
</script>''';
}

/// A title that exists in the campaign: [page] is null when it is not
/// published (GM-only or trashed).
class _Target {
  const _Target(this.page);
  final _Page? page;
}
