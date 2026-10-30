import 'dart:io';

import 'package:athar/domain/events/act_event.dart';
import 'package:athar/domain/memorization/recitation.dart';
import 'package:athar/domain/shared/local_date.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_data/quran_data.dart';

final quran = QuranText.parse(
    File('../../packages/quran-data/source/tanzil/quran-uthmani.txt').readAsStringSync());

final t0 = DateTime.utc(2026, 10, 1, 5);
var _n = 0;
ActEvent ev(EventPayload p, {int days = 0}) {
  final at = t0.add(Duration(days: days));
  return ActEvent(
      id: '${_n++}', payload: p, occurredAt: at, recordedAt: at,
      localDate: LocalDate.fromDateTime(at), deviceId: 'a');
}

void main() {
  test('words rebuild every ayah exactly, and none is a bare sign', () {
    final letter = RegExp(r'[\u0621-\u063A\u0641-\u064A\u0671-\u06D3\u06D5]');
    for (var i = 0; i < QuranIndex.ayahCount; i++) {
      final text = quran.atIndex(i);
      final words = wordsOf(text);
      expect(words.join(' '), text, reason: 'ayah index $i');
      expect(words.every(letter.hasMatch), isTrue, reason: 'ayah index $i');
    }
  });

  test('a waqf sign stays with the word before it', () {
    final words = wordsOf(quran.ayah((2, 2)));
    expect(words.where((w) => w.contains('\u06DB')), hasLength(2));
    expect(words.first.contains('\u06DB'), isFalse);
  });

  test('the page opens with its first word; the basmala is not tested', () {
    final r = PageRecitation.of(2, quran);
    expect(r.ayat.first, QuranIndex.globalIndex((2, 1)));
    expect(r.words.first.join(' '), quran.splitBasmala((2, 1))!.$2);
    // Al-Baqarah 1 is a single word, so it is shown in full.
    expect(r.revealed, isTrue);
    final p3 = PageRecitation.of(3, quran);
    expect(p3.shownWords, 1);
    expect(p3.revealed, isFalse);
  });

  test('hints count as hesitation even when the ayah is then said right', () {
    final r = PageRecitation.of(604, quran); // Al-Ikhlas, Al-Falaq, An-Nas
    r.reveal();
    r.mark(AyahResult.correct);
    r.hint();
    expect(r.hinted, isTrue);
    r.reveal();
    r.mark(AyahResult.correct);
    r.reveal();
    r.mark(AyahResult.mistake);
    while (!r.done) {
      r.reveal();
      r.mark(AyahResult.correct);
    }
    expect(r.hesitations, 1);
    expect(r.mistakes, 1);
    expect(r.grade, ReviewGrade.hard);
    expect(r.weakAyat, [r.ayat[1], r.ayat[2]]);
    final e = r.toEvent();
    expect(e.detailed, isTrue);
    expect(e.weakAyat, hasLength(2));
  });

  test('hinting every word reveals the ayah', () {
    final r = PageRecitation.of(604, quran);
    r.mark(AyahResult.correct); // ayah 1 of Al-Ikhlas, recited from the cue
    for (var i = 0; i < 10 && !r.revealed; i++) {
      r.hint();
    }
    expect(r.revealed, isTrue);
    expect(r.shownWords, r.words[1].length);
  });

  test('a clean page is easy; three mistakes send it back', () {
    final clean = PageRecitation.of(604, quran);
    while (!clean.done) {
      clean.reveal();
      clean.mark(AyahResult.correct);
    }
    expect(clean.grade, ReviewGrade.easy);
    final weak = PageRecitation.of(604, quran);
    for (var i = 0; !weak.done; i++) {
      weak.reveal();
      weak.mark(i < 3 ? AyahResult.mistake : AyahResult.correct);
    }
    expect(weak.grade, ReviewGrade.again);
  });

  test('detailed reviews round-trip; quick grades stay compact', () {
    const detailed = PageReviewed(
        page: 604, grade: ReviewGrade.hard, mistakes: 1, hesitations: 2, weakAyat: [6230, 6231], detailed: true);
    final back = ActEvent.fromJson(ev(detailed).toJson()).payload as PageReviewed;
    expect(back.toJson(), detailed.toJson());
    expect(back.detailed, isTrue);
    const quick = PageReviewed(page: 604, grade: ReviewGrade.good);
    expect(quick.toJson().containsKey('weakAyat'), isFalse);
    expect((ActEvent.fromJson(ev(quick).toJson()).payload as PageReviewed).detailed, isFalse);
  });

  test('weak ayat come from the latest recitation of each page', () {
    final weak = weakAyatByPage([
      ev(const PageReviewed(page: 1, grade: ReviewGrade.hard, weakAyat: [3], detailed: true)),
      ev(const PageReviewed(page: 2, grade: ReviewGrade.hard, weakAyat: [9, 10], detailed: true)),
      ev(const PageReviewed(page: 1, grade: ReviewGrade.good), days: 1), // quick: keeps [3]
      ev(const PageReviewed(page: 2, grade: ReviewGrade.easy, detailed: true), days: 2), // clean: clears
    ]);
    expect(weak, {1: {3}});
  });
}
