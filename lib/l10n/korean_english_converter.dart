/// 오프라인 한글 → 영문 변환 유틸리티 (외부 번역 API / DB 용량 추가 없이 0ms 동작)
/// - 국립국어원 로마자 표기법 기반 한글 음절 분해 및 주요 음운 변동 처리
/// - 한국 도로명주소 / 지번주소 공식 영문 표기 포맷 변환
/// - 흡연/금연구역 공공데이터 빈출 시설·장소 키워드 영문 치환
class KoreanEnglishConverter {
  KoreanEnglishConverter._();

  static const int _hangulBase = 0xAC00;
  static const int _hangulEnd = 0xD7A3;

  static const List<String> _initials = [
    'g', 'kk', 'n', 'd', 'tt', 'r', 'm', 'b', 'pp',
    's', 'ss', '', 'j', 'jj', 'ch', 'k', 't', 'p', 'h',
  ];

  static const List<String> _medials = [
    'a', 'ae', 'ya', 'yae', 'eo', 'e', 'yeo', 'ye', 'o',
    'wa', 'wae', 'oe', 'yo', 'u', 'wo', 'we', 'wi', 'yu', 'eu', 'ui', 'i',
  ];

  static const List<String> _finals = [
    '', 'k', 'k', 'k', 'n', 'n', 'n', 't', 'l',
    'k', 'm', 'p', 'l', 'l', 'p', 'l', 'm', 'p',
    'p', 't', 't', 'ng', 't', 't', 'k', 't', 'p', 't',
  ];

  /// 광역시·도 공식 영문 표기
  static const Map<String, String> _provinces = {
    '서울특별시': 'Seoul',
    '서울시': 'Seoul',
    '서울': 'Seoul',
    '부산광역시': 'Busan',
    '부산시': 'Busan',
    '부산': 'Busan',
    '대구광역시': 'Daegu',
    '대구시': 'Daegu',
    '대구': 'Daegu',
    '인천광역시': 'Incheon',
    '인천시': 'Incheon',
    '인천': 'Incheon',
    '광주광역시': 'Gwangju',
    '광주시': 'Gwangju',
    '광주': 'Gwangju',
    '대전광역시': 'Daejeon',
    '대전시': 'Daejeon',
    '대전': 'Daejeon',
    '울산광역시': 'Ulsan',
    '울산시': 'Ulsan',
    '울산': 'Ulsan',
    '세종특별자치시': 'Sejong',
    '세종시': 'Sejong',
    '세종': 'Sejong',
    '경기도': 'Gyeonggi-do',
    '경기': 'Gyeonggi-do',
    '강원특별자치도': 'Gangwon-do',
    '강원도': 'Gangwon-do',
    '강원': 'Gangwon-do',
    '충청북도': 'Chungcheongbuk-do',
    '충북': 'Chungcheongbuk-do',
    '충청남도': 'Chungcheongnam-do',
    '충남': 'Chungcheongnam-do',
    '전북특별자치도': 'Jeonbuk-do',
    '전라북도': 'Jeonbuk-do',
    '전북': 'Jeonbuk-do',
    '전라남도': 'Jeollanam-do',
    '전남': 'Jeollanam-do',
    '경상북도': 'Gyeongsangbuk-do',
    '경북': 'Gyeongsangbuk-do',
    '경상남도': 'Gyeongsangnam-do',
    '경남': 'Gyeongsangnam-do',
    '제주특별자치도': 'Jeju-do',
    '제주도': 'Jeju-do',
    '제주': 'Jeju-do',
  };

  /// 관용 영문 표기가 널리 쓰이는 주요 대학·랜드마크 예외 사전
  static const Map<String, String> _properNounExceptions = {
    '건국대학교': 'Konkuk University',
    '연세대학교': 'Yonsei University',
    '고려대학교': 'Korea University',
    '서울대학교': 'Seoul National University',
    '이화여자대학교': 'Ewha Womans University',
    '한양대학교': 'Hanyang University',
    '성균관대학교': 'Sungkyunkwan University',
    '중앙대학교': 'Chung-Ang University',
    '경희대학교': 'Kyung Hee University',
    '홍익대학교': 'Hongik University',
    '서강대학교': 'Sogang University',
    '동국대학교': 'Dongguk University',
    '숙명여자대학교': "Sookmyung Women's University",
    '국민대학교': 'Kookmin University',
    '숭실대학교': 'Soongsil University',
    '단국대학교': 'Dankook University',
    '세종대학교': 'Sejong University',
    '광운대학교': 'Kwangwoon University',
    '명지대학교': 'Myongji University',
    '가천대학교': 'Gachon University',
    '인하대학교': 'Inha University',
    '아주대학교': 'Ajou University',
    '경북대학교': 'Kyungpook National University',
    '부산대학교': 'Pusan National University',
    '전남대학교': 'Chonnam National University',
    '충남대학교': 'Chungnam National University',
    '영남대학교': 'Yeungnam University',
    '계명대학교': 'Keimyung University',
    '서울역': 'Seoul Station',
    '인천공항': 'Incheon Airport',
    '김포공항': 'Gimpo Airport',
    '코엑스': 'COEX',
    '롯데월드타워': 'Lotte World Tower',
    '롯데월드': 'Lotte World',
    '롯데타워': 'Lotte Tower',
    '명동': 'Myeong-dong',
    '이태원': 'Itaewon',
    '홍대입구역': 'Hongik Univ. Station',
    '홍대입구': 'Hongik Univ.',
  };

  /// 공공데이터 구역명에 자주 등장하는 시설·장소 접미사/단어 사전 (긴 키워드 우선 정렬)
  static const List<MapEntry<String, String>> _facilityKeywords = [
    MapEntry('지역아동복지센터', 'Community Child Welfare Center'),
    MapEntry('행정복지센터', 'Community Service Center'),
    MapEntry('국공립어린이집', 'Public Daycare Center'),
    MapEntry('지역아동센터', 'Community Child Center'),
    MapEntry('여자고등학교', "Girls' High School"),
    MapEntry('여자대학교', "Women's University"),
    MapEntry('여자중학교', "Girls' Middle School"),
    MapEntry('어린이공원', "Children's Park"),
    MapEntry('지하철역', 'Subway Station'),
    MapEntry('버스정류장', 'Bus Stop'),
    MapEntry('버스정류소', 'Bus Stop'),
    MapEntry('문화센터', 'Cultural Center'),
    MapEntry('주민센터', 'Community Center'),
    MapEntry('복지센터', 'Welfare Center'),
    MapEntry('어린이집', 'Daycare Center'),
    MapEntry('초등학교', 'Elementary School'),
    MapEntry('고등학교', 'High School'),
    MapEntry('근린공원', 'Neighborhood Park'),
    MapEntry('수변공원', 'Waterside Park'),
    MapEntry('체육공원', 'Sports Park'),
    MapEntry('흡연구역', 'Smoking Area'),
    MapEntry('금연구역', 'No-Smoking Zone'),
    MapEntry('흡연부스', 'Smoking Booth'),
    MapEntry('횡단보도', 'Crosswalk'),
    MapEntry('대공연장', 'Main Concert Hall'),
    MapEntry('대학교', 'University'),
    MapEntry('대학원', 'Graduate School'),
    MapEntry('중학교', 'Middle School'),
    MapEntry('유치원', 'Kindergarten'),
    MapEntry('도서관', 'Library'),
    MapEntry('연구관', 'Research Hall'),
    MapEntry('법학관', 'Law Hall'),
    MapEntry('행정관', 'Administration Bldg.'),
    MapEntry('공연장', 'Concert Hall'),
    MapEntry('체육관', 'Gymnasium'),
    MapEntry('박물관', 'Museum'),
    MapEntry('미술관', 'Art Museum'),
    MapEntry('기념관', 'Memorial Hall'),
    MapEntry('전시장', 'Exhibition Hall'),
    MapEntry('주차장', 'Parking Lot'),
    MapEntry('휴게소', 'Rest Area'),
    MapEntry('터미널', 'Terminal'),
    MapEntry('정류장', 'Bus Stop'),
    MapEntry('정류소', 'Bus Stop'),
    MapEntry('보건소', 'Public Health Center'),
    MapEntry('한의원', 'Korean Medicine Clinic'),
    MapEntry('경찰서', 'Police Station'),
    MapEntry('소방서', 'Fire Station'),
    MapEntry('우체국', 'Post Office'),
    MapEntry('출입구', 'Entrance'),
    MapEntry('흡연실', 'Smoking Room'),
    MapEntry('소공원', 'Pocket Park'),
    MapEntry('아파트', 'Apt.'),
    MapEntry('빌딩', 'Bldg.'),
    MapEntry('타워', 'Tower'),
    MapEntry('센터', 'Center'),
    MapEntry('회관', 'Hall'),
    MapEntry('병원', 'Hospital'),
    MapEntry('치과', 'Dental Clinic'),
    MapEntry('의원', 'Clinic'),
    MapEntry('약국', 'Pharmacy'),
    MapEntry('공원', 'Park'),
    MapEntry('광장', 'Plaza'),
    MapEntry('시장', 'Market'),
    MapEntry('대학', 'College'),
    MapEntry('구청', 'District Office'),
    MapEntry('시청', 'City Hall'),
    MapEntry('도청', 'Provincial Office'),
    MapEntry('법원', 'Court'),
    MapEntry('교회', 'Church'),
    MapEntry('성당', 'Catholic Church'),
    MapEntry('정문', 'Main Gate'),
    MapEntry('후문', 'Back Gate'),
    MapEntry('북문', 'North Gate'),
    MapEntry('남문', 'South Gate'),
    MapEntry('동문', 'East Gate'),
    MapEntry('서문', 'West Gate'),
    MapEntry('입구', 'Entrance'),
    MapEntry('출구', 'Exit'),
    MapEntry('좌측', 'Left'),
    MapEntry('우측', 'Right'),
    MapEntry('왼쪽', 'Left'),
    MapEntry('오른쪽', 'Right'),
    MapEntry('주변', 'Area'),
    MapEntry('일대', 'Area'),
    MapEntry('내부', 'Inside'),
    MapEntry('외부', 'Outside'),
    MapEntry('옥상', 'Rooftop'),
  ];

  /// 단독 위치어 토큰 (다른 단어의 일부가 아닐 때만 치환)
  static const Map<String, String> _standalonePositionWords = {
    '앞': 'Front',
    '뒤': 'Rear',
    '옆': 'Side',
    '안': 'Inside',
    '밖': 'Outside',
    '측': 'Side',
    '부근': 'Nearby',
    '인근': 'Nearby',
    '사이': 'Between',
  };

  static bool hasHangul(String text) {
    for (final code in text.codeUnits) {
      if (code >= _hangulBase && code <= _hangulEnd) return true;
    }
    return false;
  }

  /// 한글 문자열을 국립국어원 로마자 표기법으로 변환
  static String romanize(String input, {bool capitalize = true}) {
    if (input.isEmpty) return '';

    final codes = input.codeUnits;
    final buffer = StringBuffer();

    for (int i = 0; i < codes.length; i++) {
      final code = codes[i];
      if (code < _hangulBase || code > _hangulEnd) {
        buffer.writeCharCode(code);
        continue;
      }

      final offset = code - _hangulBase;
      final cho = offset ~/ (21 * 28);
      final jung = (offset % (21 * 28)) ~/ 28;
      final jong = offset % 28;

      // 이전 음절 종성 확인 (음운 변동 적용용)
      int? prevJong;
      if (i > 0) {
        final prevCode = codes[i - 1];
        if (prevCode >= _hangulBase && prevCode <= _hangulEnd) {
          prevJong = (prevCode - _hangulBase) % 28;
        }
      }

      // 다음 음절 초성 확인
      int? nextCho;
      if (i + 1 < codes.length) {
        final nextCode = codes[i + 1];
        if (nextCode >= _hangulBase && nextCode <= _hangulEnd) {
          nextCho = (nextCode - _hangulBase) ~/ (21 * 28);
        }
      }

      // 1. 초성 결정
      String initialStr = _initials[cho];
      if (cho == 5) {
        // 'ㄹ' 초성: 앞 받침이 ㄹ(8) 또는 ㄴ(4)이면 'l', ㅇ(21) 또는 ㅁ(16)이면 'n'
        if (prevJong == 8 || prevJong == 4) {
          initialStr = 'l';
        } else if (prevJong == 21 || prevJong == 16) {
          initialStr = 'n';
        }
      } else if (cho == 2 && prevJong == 8) {
        // 'ㄴ' 초성 앞이 'ㄹ' 받침이면 유음화 ('ll')
        initialStr = 'l';
      }

      // 2. 중성 결정
      final medialStr = _medials[jung];

      // 3. 종성 결정
      String finalStr = _finals[jong];
      if (jong != 0 && nextCho != null) {
        if (nextCho == 11) {
          // 다음이 모음(ㅇ 초성)이면 연음화
          if (jong == 1) finalStr = 'g';
          if (jong == 7) finalStr = 'd';
          if (jong == 17) finalStr = 'b';
          if (jong == 8) finalStr = 'r';
        } else if (jong == 4 && nextCho == 5) {
          // ㄴ + ㄹ → ll (예: 신림 -> Sillim)
          finalStr = 'l';
        } else if ((jong == 1 || jong == 2 || jong == 24) &&
            (nextCho == 2 || nextCho == 6)) {
          // ㄱ + ㄴ/ㅁ → ng (예: 국민 -> Gungmin)
          finalStr = 'ng';
        } else if ((jong == 17 || jong == 26) && (nextCho == 2 || nextCho == 6)) {
          // ㅂ + ㄴ/ㅁ → m (예: 입문 -> Immun)
          finalStr = 'm';
        }
      }

      buffer.write(initialStr);
      buffer.write(medialStr);
      buffer.write(finalStr);
    }

    final result = buffer.toString();
    if (!capitalize || result.isEmpty) return result;
    return _capitalizeFirst(result);
  }

  static String _capitalizeFirst(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }

  /// 한국 도로명주소 / 지번주소를 공식 영문주소 형식으로 변환
  /// 예: "서울특별시 광진구 능동로 120" -> "120, Neungdong-ro, Gwangjin-gu, Seoul"
  /// 예: "서울특별시 동작구 동작대로13길 34" -> "34, Dongjak-daero 13-gil, Dongjak-gu, Seoul"
  /// 예: "서울특별시 동작구 사당1동 462" -> "462, Sadang 1-dong, Dongjak-gu, Seoul"
  static String toEnglishAddress(String rawAddress) {
    final trimmed = rawAddress.trim();
    if (trimmed.isEmpty || !hasHangul(trimmed)) return trimmed;

    // 괄호 안 부가정보 분리 (예: "(삼평동)")
    String mainPart = trimmed;
    final parenMatch = RegExp(r'\s*\(([^)]+)\)\s*$').firstMatch(trimmed);
    if (parenMatch != null) {
      mainPart = trimmed.substring(0, parenMatch.start).trim();
    }

    final tokens = mainPart.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();
    if (tokens.isEmpty) return trimmed;

    String? province;
    final adminParts = <String>[]; // 시/군/구/읍/면/동/가/리 (큰 단위 → 작은 단위)
    String? roadPart;
    final numberParts = <String>[];
    final detailParts = <String>[];

    for (final token in tokens) {
      // 1. 광역시·도
      if (province == null && _provinces.containsKey(token)) {
        province = _provinces[token];
        continue;
      }

      // 2. 도로명 토큰 (예: 능동로, 강남대로, 동작대로13길, 여의대방로22나길, 신대방2나길)
      final convertedRoad = _tryConvertRoadToken(token);
      if (convertedRoad != null) {
        roadPart = convertedRoad;
        continue;
      }

      // 3. 행정구역 토큰 (시/군/구/읍/면/동/가/리)
      final convertedAdmin = _tryConvertAdminToken(token);
      if (convertedAdmin != null) {
        adminParts.add(convertedAdmin);
        continue;
      }

      // 4. 번지/건물번호 (예: 120, 1015-50, 산12-3)
      if (RegExp(r'^산?\d+(?:-\d+)?$').hasMatch(token)) {
        final cleaned = token.startsWith('산') ? 'San ${token.substring(1)}' : token;
        numberParts.add(cleaned);
        continue;
      }

      // 5. 기타 상세 (층수, 건물명 등)
      detailParts.add(toEnglishAreaName(token));
    }

    // 영문 주소 순서: [상세], [번호], [도로명], [작은 행정구역 -> 큰 행정구역], [시·도]
    final ordered = <String>[];
    if (detailParts.isNotEmpty) {
      ordered.add(detailParts.join(' '));
    }
    if (numberParts.isNotEmpty) {
      ordered.add(numberParts.join(' '));
    }
    if (roadPart != null) {
      ordered.add(roadPart);
    }
    for (int i = adminParts.length - 1; i >= 0; i--) {
      ordered.add(adminParts[i]);
    }
    if (province != null) {
      ordered.add(province);
    }

    return ordered.isNotEmpty ? ordered.join(', ') : romanize(trimmed);
  }

  static String? _tryConvertRoadToken(String token) {
    // 패턴 A: (이름)(대로|로)(숫자+선택한글)(길) — 예: 동작대로13길, 여의대방로22나길, 상도로39길
    final complexRoad = RegExp(r'^([가-힣]+?)(대로|로)(\d+[가-힣]?)(길)$').firstMatch(token);
    if (complexRoad != null) {
      final base = romanize(complexRoad.group(1)!);
      final roadSuffix = complexRoad.group(2) == '대로' ? 'daero' : 'ro';
      final subRaw = complexRoad.group(3)!;
      final subEng = _convertSubRoadNumber(subRaw);
      return '$base-$roadSuffix $subEng-gil';
    }

    // 패턴 B: (이름)(숫자+선택한글)(길|로) — 예: 신대방2나길, 테헤란로, 능동로, 강남대로
    final simpleRoad = RegExp(r'^([가-힣]+?)(\d+[가-힣]?)?(대로|로|길)$').firstMatch(token);
    if (simpleRoad != null) {
      final stem = simpleRoad.group(1)!;
      final numPart = simpleRoad.group(2);
      final suffixKor = simpleRoad.group(3)!;
      // 1글자 도로명 오탐 방지 (예: '대로' 단독 제외)
      if (stem.isEmpty) return null;
      final base = romanize(stem);
      final suffixEng = switch (suffixKor) {
        '대로' => 'daero',
        '로' => 'ro',
        _ => 'gil',
      };
      if (numPart != null && numPart.isNotEmpty) {
        return '$base ${_convertSubRoadNumber(numPart)}-$suffixEng';
      }
      return '$base-$suffixEng';
    }

    return null;
  }

  static String _convertSubRoadNumber(String raw) {
    // 예: "22나" -> "22na", "13" -> "13"
    final match = RegExp(r'^(\d+)([가-힣]+)$').firstMatch(raw);
    if (match != null) {
      return '${match.group(1)}${romanize(match.group(2)!, capitalize: false)}';
    }
    return raw;
  }

  static String? _tryConvertAdminToken(String token) {
    // 예: 사당1동, 종로3가, 강남구, 수원시, 가평군, 무안읍, 삼향면, 신리
    final match = RegExp(r'^([가-힣]+?)(\d+)?(시|군|구|읍|면|동|가|리)$').firstMatch(token);
    if (match == null) return null;

    final stem = match.group(1)!;
    final numPart = match.group(2);
    final suffixKor = match.group(3)!;
    if (stem.isEmpty) return null;

    final base = romanize(stem);
    final suffixEng = switch (suffixKor) {
      '시' => 'si',
      '군' => 'gun',
      '구' => 'gu',
      '읍' => 'eup',
      '면' => 'myeon',
      '동' => 'dong',
      '가' => 'ga',
      '리' => 'ri',
      _ => '',
    };

    if (numPart != null && numPart.isNotEmpty) {
      return '$base $numPart-$suffixEng';
    }
    return '$base-$suffixEng';
  }

  /// 흡연/금연구역 명칭을 영문으로 변환 (공공데이터 키워드 + 관용명 + 로마자)
  static String toEnglishAreaName(String rawName) {
    final trimmed = rawName.trim();
    if (trimmed.isEmpty || !hasHangul(trimmed)) return trimmed;

    // 1. 출구/층수 등 숫자 결합 패턴 선치환
    String text = trimmed;
    text = text.replaceAllMapped(
      RegExp(r'(\d+)\s*번\s*출구'),
      (m) => ' Exit ${m.group(1)} ',
    );
    text = text.replaceAllMapped(
      RegExp(r'지하\s*(\d+)\s*층'),
      (m) => ' B${m.group(1)} ',
    );
    text = text.replaceAllMapped(
      RegExp(r'(\d+)\s*층'),
      (m) => ' ${m.group(1)}F ',
    );
    text = text.replaceAllMapped(
      RegExp(r'(\d+)\s*호관'),
      (m) => ' Bldg. ${m.group(1)} ',
    );

    final tokens = text.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();
    final convertedTokens = <String>[];

    for (final token in tokens) {
      convertedTokens.add(_convertNameToken(token));
    }

    return convertedTokens.join(' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static String _convertNameToken(String token) {
    if (!hasHangul(token)) return token;

    // 1. 관용 고유명사 정확 일치
    final exactProper = _properNounExceptions[token];
    if (exactProper != null) return exactProper;

    // 2. 광역시·도 정확 일치
    final exactProvince = _provinces[token];
    if (exactProvince != null) return exactProvince;

    // 3. 단독 위치어 정확 일치 ('앞', '뒤', '옆' 등)
    final standalonePos = _standalonePositionWords[token];
    if (standalonePos != null) return standalonePos;

    // 4. 관용 고유명사 접두사 포함 (예: '건국대학교병원' 등)
    for (final entry in _properNounExceptions.entries) {
      if (token.startsWith(entry.key) && token.length > entry.key.length) {
        final rest = token.substring(entry.key.length);
        return '${entry.value} ${_convertNameToken(rest)}';
      }
    }

    // 5. 시설/장소 키워드 정확 일치 또는 접미사 일치 (예: '신남성초등학교', '상허도서관', '샘지역아동센터')
    for (final entry in _facilityKeywords) {
      if (token == entry.key) {
        return entry.value;
      }
      if (token.endsWith(entry.key) && token.length > entry.key.length) {
        final prefix = token.substring(0, token.length - entry.key.length);
        final prefixEng = _convertNameToken(prefix);
        return '$prefixEng ${entry.value}';
      }
    }

    // 6. 지하철역 접미사 ('강남역' -> 'Gangnam Station', 2글자 이상 어간)
    if (token.endsWith('역') && token.length >= 3) {
      final stem = token.substring(0, token.length - 1);
      if (hasHangul(stem)) {
        return '${romanize(stem)} Station';
      }
    }

    // 7. 도로명 또는 행정구역 토큰이 구역명에 포함된 경우 (예: '강남대로', '사당동')
    final roadEng = _tryConvertRoadToken(token);
    if (roadEng != null) return roadEng;

    // 8. 일반 고유명사/상호명 → 로마자 표기
    return romanize(token);
  }
}
