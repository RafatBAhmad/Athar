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

/// Marks that only the Uthmani Quran script uses here: alef wasla, the
/// superscript alef and the small Quranic annotation signs.
final _quranScript = RegExp(r'[\u0671\u0670\u06D6-\u06ED]');

/// Whether [s] contains Quran text in the verified Uthmani script.
bool hasQuranScript(String s) => _quranScript.hasMatch(s);

/// Tanween, fatha, damma, kasra, shadda and sukun.
final _tashkeel = RegExp(r'[\u064B-\u0652]');

/// [s] without diacritics, for readers who find them heavy. Text that holds
/// any Quran is returned exactly as it is: the Quran is never altered.
String withoutTashkeel(String s) => hasQuranScript(s) ? s : s.replaceAll(_tashkeel, '');
