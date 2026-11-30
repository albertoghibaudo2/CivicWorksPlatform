import 'package:flutter_test/flutter_test.dart';
import 'package:civic_works_app/models/project_model.dart';

void main() {
  test('Project.fromJson maps fields and applies defaults', () {
    final json = {
      'id': 1,
      'title': 'Illuminación de mi cuadra',
      'description': 'Poner luces LED',
      'latitude': -34.6,
      'longitude': -58.38,
      'country': 'Argentina',
      'zone': 'Centro',
      'status': 'PROPOSED',
      'approvalVotes': 5,
    };

    final p = Project.fromJson(json);

    expect(p.id, 1);
    expect(p.title, 'Illuminación de mi cuadra');
    expect(p.status, 'PROPOSED');
    expect(p.country, 'Argentina');
    expect(p.zone, 'Centro');
    expect(p.approvalVotes, 5);
    // Missing numeric/collection fields fall back to safe defaults.
    expect(p.budgetRequired, 0.0);
    expect(p.budgetCollected, 0.0);
    expect(p.sponsorsCount, 0);
    expect(p.tags, isEmpty);
    expect(p.targetVotes, 0);
  });

  test('Project status values cover the US-010 map categories', () {
    const statuses = ['PROPOSED', 'FUNDING', 'IN_PROGRESS', 'COMPLETED'];
    for (final s in statuses) {
      final p = Project.fromJson({
        'title': 'x',
        'description': '',
        'latitude': 0.0,
        'longitude': 0.0,
        'country': 'Argentina',
        'zone': 'z',
        'status': s,
        'approvalVotes': 0,
      });
      expect(p.status, s);
    }
  });
}
