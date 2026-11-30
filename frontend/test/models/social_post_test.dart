import 'package:flutter_test/flutter_test.dart';
import 'package:civic_works_app/models/social_post.dart';

void main() {
  test('SocialPost.fromJson maps threading and media fields', () {
    final json = {
      'id': 'post-1',
      'projectId': 1,
      'content': 'Respondo a esto',
      'authorName': 'Ana',
      'authorId': 2,
      'timestamp': 1700000000000,
      'channel': 'LOCAL',
      'parentPostId': 'post-0',
      'mediaType': 'IMAGE',
      'imageUrls': ['https://example.com/a.png'],
      'budgetProposalId': 9,
      'budgetAmount': '1500',
    };

    final p = SocialPost.fromJson(json);

    expect(p.id, 'post-1');
    expect(p.parentPostId, 'post-0'); // US-012: reply linkage
    expect(p.mediaType, 'IMAGE');
    expect(p.imageUrls, ['https://example.com/a.png']);
    expect(p.budgetProposalId, 9);
    expect(p.budgetAmount, '1500');
  });

  test('SocialPost.fromJson applies safe defaults when fields are missing', () {
    final p = SocialPost.fromJson({
      'id': '1',
      'projectId': 1,
      'content': '',
      'authorName': '',
      'authorId': 1,
      'timestamp': 0,
      'channel': 'LOCAL',
    });

    expect(p.mediaType, 'TEXT');
    expect(p.imageUrls, isEmpty);
    expect(p.parentPostId, isNull);
    expect(p.documentUrl, isNull);
    expect(p.changeRequestId, isNull);
  });
}
