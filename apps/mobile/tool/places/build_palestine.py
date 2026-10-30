"""Builds palestine.tsv from countries-states-cities-database (ODbL 1.0).

Download json/countries+states+cities.json from
https://github.com/dr5hn/countries-states-cities-database and pass its path:

    python3 tool/places/build_palestine.py countries+states+cities.json

Settlements are removed and Salfit city is added. Arabic names are ours.
The five ids already stored on users' phones keep their earlier coordinates.
"""
import json
import re
import sys

GOVERNORATES = {  # in the database's naming, north to south
    'Jenin': ('jenin', 'جنين'),
    'Tubas': ('tubas', 'طوباس'),
    'Tulkarm': ('tulkarm', 'طولكرم'),
    'Nablus': ('nablus', 'نابلس'),
    'Qalqilya': ('qalqilya', 'قلقيلية'),
    'Salfit': ('salfit', 'سلفيت'),
    'Ramallah': ('ramallah', 'رام الله والبيرة'),
    'Jericho': ('jericho', 'أريحا والأغوار'),
    'Jerusalem (Quds)': ('jerusalem', 'القدس'),
    'Bethlehem': ('bethlehem', 'بيت لحم'),
    'Hebron': ('hebron', 'الخليل'),
    'North Gaza': ('north-gaza', 'شمال غزة'),
    'Gaza': ('gaza', 'غزة'),
    'Deir El Balah': ('deir-al-balah', 'دير البلح'),
    'Khan Yunis': ('khan-yunis', 'خان يونس'),
    'Rafah': ('rafah', 'رفح'),
}

ARABIC = {
    'Al-Dawha': 'الدوحة', 'al-Khader': 'الخضر', 'al-Ubeidiya': 'العبيدية', 'Battir': 'بتير',
    'Beit Fajjar': 'بيت فجار', 'Beit Jala': 'بيت جالا', 'Beit Sahour': 'بيت ساحور', 'Bethlehem': 'بيت لحم',
    'Husan': 'حوسان', 'Nahalin': 'نحالين', "Tuqu'": 'تقوع', "Za'atara": 'زعترة',
    'az-Zawayda': 'الزوايدة', 'Deir al-Balah': 'دير البلح',
    'Al-Zahra': 'الزهراء', 'Gaza City': 'مدينة غزة',
    'ad-Dhahiriya': 'الظاهرية', 'as-Samu': 'السموع', "Bani Na'im": 'بني نعيم', "Beit 'Awwa": 'بيت عوا',
    'Beit Ula': 'بيت أولا', 'Beit Ummar': 'بيت أمر', 'Deir Sammit': 'دير سامت', 'Dura': 'دورا',
    'Halhul': 'حلحول', 'Hebron': 'الخليل', 'Idhna': 'إذنا', 'Kharas': 'خاراس', 'Nuba': 'نوبا',
    "Sa'ir": 'سعير', 'Surif': 'صوريف', 'Taffuh': 'تفوح', 'Tarqumiya': 'ترقوميا', 'Yatta': 'يطا',
    'Ajjah': 'عجة', 'al-Yamun': 'اليامون', 'Arrabah': 'عرابة', 'Burqin': 'برقين',
    "Deir Abu Da'if": 'دير أبو ضعيف', 'Jaba': 'جبع', 'Jenin': 'جنين', 'Kafr Dan': 'كفر دان',
    'Kafr Rai': 'كفر راعي', 'Meithalun': 'ميثلون', 'Qabatiya': 'قباطية', 'Silat ad-Dhahr': 'سيلة الظهر',
    'Silat al-Harithiya': 'سيلة الحارثية', "Ya'bad": 'يعبد', 'Zababdeh': 'الزبابدة',
    'al-Auja': 'العوجا', 'al-Jiftlik': 'الجفتلك', 'Jericho': 'أريحا',
    'Abu Dis': 'أبو ديس', 'Ar-Ram': 'الرام', "Beit 'Anan": 'بيت عنان', 'Biddu': 'بدو',
    'Bir Nabala': 'بير نبالا', 'East Jerusalem': 'القدس', 'Hizma': 'حزما', 'Kafr Aqab': 'كفر عقب',
    'Qalandiya': 'قلنديا', 'Qatanna': 'قطنة',
    'Abasan al-Kabira': 'عبسان الكبيرة', 'Abasan al-Saghira': 'عبسان الصغيرة', 'Al-Qarara': 'القرارة',
    'Bani Suheila': 'بني سهيلا', 'Khan Yunis': 'خان يونس', 'Khuzaʽa': 'خزاعة',
    'Aqraba': 'عقربا', 'Asira ash-Shamaliya': 'عصيرة الشمالية', 'Beit Furik': 'بيت فوريك', 'Beita': 'بيتا',
    'Huwara': 'حوارة', 'Jammain': 'جماعين', 'Nablus': 'نابلس', 'Qabalan': 'قبلان', 'Sebastia': 'سبسطية',
    'Beit Hanoun': 'بيت حانون', 'Beit Lahia': 'بيت لاهيا', 'Izbat Beit Hanoun': 'عزبة بيت حانون',
    'Jabalia': 'جباليا',
    'Azzun': 'عزون', 'Hableh': 'حبلة', 'Kafr Thulth': 'كفر ثلث', 'Qalqilya': 'قلقيلية',
    'Al Qarya as Suwaydiya': 'القرية السويدية', 'Al-Bayuk': 'البيوك', 'Al-Mawasi': 'المواصي',
    'Rafah': 'رفح', 'Shokat as-Sufi': 'شوكة الصوفي',
    'Al-Bireh': 'البيرة', "al-Mazra'a ash-Sharqiya": 'المزرعة الشرقية',
    'Bani Zeid al-Sharqiya': 'بني زيد الشرقية', 'Beit Liqya': 'بيت لقيا', 'Beitunia': 'بيتونيا',
    'Bir Zeit': 'بيرزيت', 'Deir Dibwan': 'دير دبوان', 'Deir Jarir': 'دير جرير',
    'Kharbatha al-Misbah': 'خربثا المصباح', "Ni'lin": 'نعلين', 'Ramallah': 'رام الله', 'Rawabi': 'روابي',
    'Silwad': 'سلواد', 'Sinjil': 'سنجل', 'Turmus Ayya': 'ترمسعيا',
    'az-Zawiya': 'الزاوية', 'Biddya': 'بديا', 'Bruqin': 'بروقين', 'Deir Ballut': 'دير بلوط',
    'Deir Istiya': 'دير استيا', 'Farkha': 'فرخة', 'Haris': 'حارس', 'Iskaka': 'اسكاكا',
    'Kafr ad-Dik': 'كفر الديك', 'Kifl Hares': 'كفل حارس', 'Marda': 'مردا', 'Mas-ha': 'مسحة',
    'Qarawat Bani Hassan': 'قراوة بني حسان', 'Qira': 'قيرة', 'Rafat': 'رافات', 'Salfit': 'سلفيت',
    'Sarta': 'سرطة', 'Yasuf': 'ياسوف',
    "Al 'Aqaba": 'العقبة', 'Tammun': 'طمون', 'Tubas': 'طوباس',
    'Anabta': 'عنبتا', 'Attil': 'عتيل', "Bal'a": 'بلعا', 'Baqa ash-Sharqiyya': 'باقة الشرقية',
    'Beit Lid': 'بيت ليد', 'Qaffin': 'قفين', 'Tulkarm': 'طولكرم',
}

SETTLEMENTS = {'Har Adar', 'Modiin Ilit'}
LEGACY = {  # id, lat, lon already stored on phones
    'East Jerusalem': ('jerusalem', 31.7683, 35.2137),
    'Ramallah': ('ramallah', 31.9038, 35.2034),
    'Nablus': ('nablus', 32.2211, 35.2544),
    'Salfit': ('salfit', 32.0853, 35.1808),
    'Hebron': ('hebron', 31.5326, 35.0998),
    'Gaza City': ('gaza', 31.5017, 34.4668),
}


def slug(name):
    return re.sub(r'[^a-z0-9]+', '-', name.lower().replace("'", '').replace('ʽ', '')).strip('-')


def main(path):
    data = json.load(open(path))
    ps = next(c for c in data if c['iso2'] == 'PS')
    states = {s['name']: s for s in ps['states']}
    rows = []
    for name, (gid, gar) in GOVERNORATES.items():
        cities = [c for c in states[name]['cities'] if c['name'] not in SETTLEMENTS]
        if name == 'Salfit' and not any(c['name'] == 'Salfit' for c in cities):
            cities.append({'name': 'Salfit'})
        for c in cities:
            n = c['name']
            if n in LEGACY:
                pid, lat, lon = LEGACY[n]
            else:
                pid, lat, lon = 'ps-' + slug(n), float(c['latitude']), float(c['longitude'])
            rows.append((gid, gar, pid, ARABIC[n], n, round(lat, 4), round(lon, 4)))
    assert len({r[2] for r in rows}) == len(rows), 'duplicate ids'
    out = 'tool/places/palestine.tsv'
    with open(out, 'w') as f:
        f.write('# Generated by tool/places/build_palestine.py. Coordinates: countries-states-cities-database,\n')
        f.write('# ODbL 1.0 (https://github.com/dr5hn/countries-states-cities-database).\n')
        f.write('governorate\tgovernorate_ar\tid\tname_ar\tname_en\tlat\tlon\n')
        for r in rows:
            f.write('\t'.join(map(str, r)) + '\n')
    print(f'{len(rows)} localities -> {out}')


if __name__ == '__main__':
    main(sys.argv[1])
