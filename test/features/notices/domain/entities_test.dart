import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/domain/entities/localized_text.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';

void main() {
  const title = LocalizedText(en: 'Exam reminder', bn: 'পরীক্ষার অনুস্মারক');

  group('LocalizedText.of', () {
    test('returns the text for en and bn', () {
      expect(title.of('en'), 'Exam reminder');
      expect(title.of('bn'), 'পরীক্ষার অনুস্মারক');
    });

    test('falls back to English for any other language', () {
      expect(title.of('fr'), 'Exam reminder');
    });
  });

  group('Notice', () {
    final notice = Notice(
      id: 'n_003',
      category: NoticeCategory.exams,
      title: title,
      body: const LocalizedText(
        en: 'Starts at 10 AM.',
        bn: 'সকাল ১০টায় শুরু।',
      ),
      publishedAt: DateTime.utc(2026, 12, 10, 16),
      isRead: false,
    );

    test('two notices with the same values are equal', () {
      expect(notice, notice.copyWith());
    });

    test('copyWith changes only what it is given', () {
      final read = notice.copyWith(isRead: true);

      expect(read.isRead, isTrue);
      expect(read.id, notice.id);
      expect(read, isNot(notice));
    });
  });

  test('category names match the API values', () {
    expect(NoticeCategory.values.byName('classes'), NoticeCategory.classes);
  });
}
