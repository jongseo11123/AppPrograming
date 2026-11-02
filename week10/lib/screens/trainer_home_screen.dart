import 'package:flutter/material.dart';

import '../models/member.dart';
import '../models/member_store.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/member_card.dart';
import 'add_member_screen.dart';
import 'member_detail_screen.dart';

/// 트레이너 홈: 인사, 회원 수 요약, 검색, 회원 목록.
class TrainerHomeScreen extends StatefulWidget {
  const TrainerHomeScreen({
    super.key,
    required this.store,
    required this.trainerName,
  });

  final MemberStore store;
  final String trainerName;

  @override
  State<TrainerHomeScreen> createState() => _TrainerHomeScreenState();
}

class _TrainerHomeScreenState extends State<TrainerHomeScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openAddMember() async {
    // 남아 있는 안내가 다음 화면의 저장 버튼을 가리지 않게 먼저 치운다.
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    final added = await Navigator.of(context).push<Member>(
      MaterialPageRoute(builder: (_) => AddMemberScreen(store: widget.store)),
    );
    if (added == null || !mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('${added.name} 회원을 추가했습니다')));
  }

  void _openDetail(Member member) {
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MemberDetailScreen(store: widget.store, member: member),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddMember,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text(
          '회원 추가',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        // 저장소가 바뀔 때마다(회원·기록 추가/삭제) 다시 그린다.
        child: ListenableBuilder(
          listenable: widget.store,
          builder: (context, _) {
            final members = widget.store.members;
            final filtered = members
                .where((m) => m.name.contains(_query))
                .toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Header(
                  trainerName: widget.trainerName,
                  totalCount: members.length,
                  todayCount: widget.store.recordedTodayCount,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    kPagePadding,
                    16,
                    kPagePadding,
                    4,
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _query = value.trim()),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: '회원 이름 검색',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: '검색어 지우기',
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                            ),
                    ),
                  ),
                ),
                Expanded(child: _buildList(members, filtered)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildList(List<Member> members, List<Member> filtered) {
    if (members.isEmpty) {
      return const EmptyState(
        icon: Icons.group_outlined,
        title: '등록된 회원이 없습니다',
        description: '아래 "회원 추가" 버튼으로 첫 회원을 등록하세요.',
      );
    }
    if (filtered.isEmpty) {
      return EmptyState(
        icon: Icons.search_off,
        title: '"$_query" 검색 결과가 없습니다',
        description: '이름을 다시 확인해 보세요.',
      );
    }
    return ListView.separated(
      // 아래 여백은 회원 추가 버튼에 마지막 카드가 가리지 않게 넉넉히 둔다.
      padding: const EdgeInsets.fromLTRB(kPagePadding, 12, kPagePadding, 96),
      itemCount: filtered.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final member = filtered[index];
        return MemberCard(
          key: ValueKey(member.id),
          member: member,
          onTap: () => _openDetail(member),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.trainerName,
    required this.totalCount,
    required this.todayCount,
  });

  final String trainerName;
  final int totalCount;
  final int todayCount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(kPagePadding, 12, 8, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '$trainerName 트레이너님',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                  ),
                ),
              ),
              IconButton(
                tooltip: '시작 화면으로',
                icon: const Icon(Icons.logout),
                color: AppColors.textSub,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text.rich(
            TextSpan(
              style: const TextStyle(fontSize: 15, color: AppColors.textSub),
              children: [
                const TextSpan(text: '전체 회원 '),
                _count('$totalCount명'),
                const TextSpan(text: '  ·  오늘 기록 '),
                _count('$todayCount명'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  TextSpan _count(String text) {
    return TextSpan(
      text: text,
      style: const TextStyle(
        fontWeight: FontWeight.w700,
        color: AppColors.text,
      ),
    );
  }
}
