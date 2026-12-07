import 'package:flutter_test/flutter_test.dart';
import 'package:smoke_finder/l10n/korean_english_converter.dart';

void main() {
  group('KoreanEnglishConverter.romanize', () {
    test('handles standard syllables and common phonological rules', () {
      expect(KoreanEnglishConverter.romanize('강남'), 'Gangnam');
      expect(KoreanEnglishConverter.romanize('종로'), 'Jongno');
      expect(KoreanEnglishConverter.romanize('신림'), 'Sillim');
      expect(KoreanEnglishConverter.romanize('동작'), 'Dongjak');
      expect(KoreanEnglishConverter.romanize('능동'), 'Neungdong');
    });
  });

  group('KoreanEnglishConverter.toEnglishAddress', () {
    test('converts real Supabase road addresses cleanly', () {
      expect(
        KoreanEnglishConverter.toEnglishAddress('서울특별시 광진구 능동로 120'),
        '120, Neungdong-ro, Gwangjin-gu, Seoul',
      );
      expect(
        KoreanEnglishConverter.toEnglishAddress('서울특별시 동작구 동작대로13길 34'),
        '34, Dongjak-daero 13-gil, Dongjak-gu, Seoul',
      );
      expect(
        KoreanEnglishConverter.toEnglishAddress('서울특별시 동작구 여의대방로22나길 82'),
        '82, Yeouidaebang-ro 22na-gil, Dongjak-gu, Seoul',
      );
      expect(
        KoreanEnglishConverter.toEnglishAddress('서울특별시 동작구 신대방2나길 22'),
        '22, Sindaebang 2na-gil, Dongjak-gu, Seoul',
      );
      expect(
        KoreanEnglishConverter.toEnglishAddress('서울특별시 동작구 사당로 146'),
        '146, Sadang-ro, Dongjak-gu, Seoul',
      );
    });

    test('converts real Supabase lot addresses cleanly', () {
      expect(
        KoreanEnglishConverter.toEnglishAddress('서울특별시 광진구 화양동 1'),
        '1, Hwayang-dong, Gwangjin-gu, Seoul',
      );
      expect(
        KoreanEnglishConverter.toEnglishAddress('서울특별시 동작구 사당1동 462'),
        '462, Sadang 1-dong, Dongjak-gu, Seoul',
      );
      expect(
        KoreanEnglishConverter.toEnglishAddress('서울특별시 동작구 사당동 1015-50'),
        '1015-50, Sadang-dong, Dongjak-gu, Seoul',
      );
    });
  });

  group('KoreanEnglishConverter.toEnglishAreaName', () {
    test('converts real Supabase smoking and non-smoking area names', () {
      expect(
        KoreanEnglishConverter.toEnglishAreaName('건국대학교 상허연구관'),
        'Konkuk University Sangheo Research Hall',
      );
      expect(
        KoreanEnglishConverter.toEnglishAreaName('건국대학교 행정관 뒤'),
        'Konkuk University Administration Bldg. Rear',
      );
      expect(
        KoreanEnglishConverter.toEnglishAreaName('건국대학교 법학관 앞'),
        'Konkuk University Law Hall Front',
      );
      expect(
        KoreanEnglishConverter.toEnglishAreaName('건국대학교 상허도서관 입구'),
        'Konkuk University Sangheo Library Entrance',
      );
      expect(
        KoreanEnglishConverter.toEnglishAreaName('상도 지역아동복지센터'),
        'Sangdo Community Child Welfare Center',
      );
      expect(
        KoreanEnglishConverter.toEnglishAreaName('샘지역아동센터'),
        'Saem Community Child Center',
      );
      expect(
        KoreanEnglishConverter.toEnglishAreaName('신남성초등학교'),
        'Sinnamseong Elementary School',
      );
      expect(
        KoreanEnglishConverter.toEnglishAreaName('강남역 9번 출구 흡연구역'),
        'Gangnam Station Exit 9 Smoking Area',
      );
    });
  });
}
