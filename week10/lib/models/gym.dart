/// 헬스장 한 곳.
class Gym {
  const Gym(this.name, this.area);

  final String name;
  final String area;
}

/// 검색에 쓰는 예시 헬스장 목록. 서버가 없어서 앱 안에 적어 둔 가짜 목록이다.
const sampleGyms = [
  Gym('바른핏 휘트니스 역삼점', '서울 강남구'),
  Gym('바른핏 휘트니스 잠실점', '서울 송파구'),
  Gym('오름짐 합정점', '서울 마포구'),
  Gym('단단 PT스튜디오 성수점', '서울 성동구'),
  Gym('하루운동 판교점', '경기 성남시'),
  Gym('모두의헬스 둔산점', '대전 서구'),
  Gym('철인짐 서면점', '부산 부산진구'),
];

/// 이름이나 지역에 검색어가 들어 있는 헬스장.
List<Gym> searchGyms(String query) {
  final q = query.trim();
  if (q.isEmpty) return const [];
  return sampleGyms
      .where((g) => g.name.contains(q) || g.area.contains(q))
      .toList();
}
