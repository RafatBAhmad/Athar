/// Harakat, Quranic annotation marks and tatweel.
final _harakat = RegExp(r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640]');

/// Folds Arabic spelling variants so a search finds what the user meant:
/// drops harakat and tatweel, and unifies alef, ya and ta marbuta forms.
String foldArabic(String s) => s
    .replaceAll(_harakat, '')
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll('ى', 'ي')
    .replaceAll('ة', 'ه')
    .toLowerCase();
