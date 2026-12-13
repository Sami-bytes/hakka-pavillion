
/// Formats a date as yyyy-MM-dd, the format stored in the database.
/// Zero-padding matters: "2026-12-05" sorts correctly as text, "2026-12-5" doesn't.
String toDbDate(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';