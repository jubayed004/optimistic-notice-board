/// The three kinds of notice the school sends.
///
/// The names match the API's `category` values (`exams`, `classes`, `general`), so the data
/// layer can map a string with `NoticeCategory.values.byName`.
enum NoticeCategory { exams, classes, general }
