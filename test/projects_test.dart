import 'package:flutter_test/flutter_test.dart';
import 'package:fzy_portfolio/features/projects/data/local_project_repository.dart';
import 'package:fzy_portfolio/features/projects/presentation/providers/projects_provider.dart';

void main() {
  final provider = ProjectsProvider(const LocalProjectRepository());

  test('contains the CV projects in order', () {
    expect(
      provider.projects.map((p) => p.id),
      ['ealzo', 'furnyshop', 'mindiko', 'washsouq', 'thumbi', 'sportvince'],
    );
  });

  test('ids are unique and every project has content', () {
    final ids = provider.projects.map((p) => p.id).toSet();
    expect(ids.length, provider.projects.length);
    for (final p in provider.projects) {
      expect(p.contributions, isNotEmpty, reason: p.id);
      expect(p.technologies, isNotEmpty, reason: p.id);
      expect(p.keyFeatures, isNotEmpty, reason: p.id);
    }
  });

  test('spotlight is Ealzo and is excluded from others', () {
    expect(provider.spotlight.id, 'ealzo');
    expect(provider.others.any((p) => p.id == 'ealzo'), isFalse);
    expect(provider.others.length, 5);
  });

  test('only Ealzo links to an external website', () {
    expect(provider.byId('ealzo')?.websiteUrl, 'https://landing.ealzo.com/');
    expect(provider.projects.where((p) => p.hasWebsite).map((p) => p.id), ['ealzo']);
  });

  test('Thumbi links to Google Play only', () {
    final thumbi = provider.byId('thumbi');
    expect(thumbi?.playStoreUrl, 'https://play.google.com/store/apps/details?id=com.thumbi.app');
    expect(thumbi?.hasAppStore, isFalse);
  });

  test('store links match each project', () {
    String? play(String id) => provider.byId(id)?.playStoreUrl;
    String? app(String id) => provider.byId(id)?.appStoreUrl;
    expect(play('ealzo'), 'https://play.google.com/store/apps/details?id=com.ealzo.app');
    expect(app('ealzo'), 'https://apps.apple.com/in/app/ealzo/id6791051663');
    expect(play('furnyshop'), 'https://play.google.com/store/apps/details?id=com.furnyshop.app');
    expect(app('furnyshop'), 'https://apps.apple.com/in/app/furnyshop/id6737678409');
    expect(play('mindiko'), 'https://play.google.com/store/apps/details?id=com.calltalk.app');
    expect(app('mindiko'), isNull);
    expect(play('washsouq'), 'https://play.google.com/store/apps/details?id=com.washsouq.app');
    expect(app('washsouq'), 'https://apps.apple.com/in/app/washsouq/id6751042232');
  });

  test('Sportvince links to both app stores', () {
    final sportvince = provider.byId('sportvince');
    expect(
      sportvince?.playStoreUrl,
      'https://play.google.com/store/apps/details?id=com.sports.sportivo_user',
    );
    expect(sportvince?.appStoreUrl, 'https://apps.apple.com/in/app/sportvince/id6692614962');
  });

  test('byId and next wrap around', () {
    expect(provider.byId('mindiko')?.name, 'Mindiko');
    expect(provider.byId('missing'), isNull);
    expect(provider.next(provider.projects.last).id, 'ealzo');
  });
}
