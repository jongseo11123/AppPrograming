import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '공지 앱',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: const NoticePage(),
    );
  }
}

// 모의 서비스: 2초 기다린 뒤 공지를 주거나, 실패 모드면 오류를 낸다
class NoticeService {
  bool fail = false;

  Future<List<String>> fetchNotices() async {
    await Future.delayed(const Duration(seconds: 2));
    if (fail) throw Exception('서버에 연결할 수 없습니다');
    return ['중간고사 일정 안내', '6주차 과제 제출 안내', '도서관 운영 시간 변경'];
  }
}

enum LoadState { idle, loading, success, failure }

class NoticePage extends StatefulWidget {
  const NoticePage({super.key});

  @override
  State<NoticePage> createState() => _NoticePageState();
}

class _NoticePageState extends State<NoticePage> {
  final _service = NoticeService();
  LoadState _state = LoadState.idle;
  List<String> _notices = [];
  String _error = '';
  int _requestCount = 0;

  Future<void> _load() async {
    if (_state == LoadState.loading) return; // AC5: 로딩 중 중복 요청 막기

    // await 전: 로딩 상태로 바꾸고 요청 횟수 증가
    setState(() {
      _state = LoadState.loading;
      _requestCount++;
    });

    try {
      final result = await _service.fetchNotices();
      // await 후 (성공)
      setState(() {
        _notices = result;
        _state = LoadState.success;
      });
    } catch (e) {
      // await 후 (실패)
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _state = LoadState.failure;
      });
    }
  }

  Widget _body() {
    switch (_state) {
      case LoadState.idle:
        return const Text('버튼을 눌러 공지를 불러오세요.');
      case LoadState.loading: // AC1
        return const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('공지를 불러오는 중...'),
          ],
        );
      case LoadState.success: // AC2
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final n in _notices)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.campaign),
                  title: Text(n),
                ),
              ),
          ],
        );
      case LoadState.failure: // AC3, AC4
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 12),
            Text(_error, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh),
              label: const Text('다시 시도'),
            ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = _state == LoadState.loading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('공지사항'),
        actions: [
          const Text('실패 모드'),
          Switch(
            value: _service.fail,
            onChanged: (v) => setState(() => _service.fail = v),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: loading ? null : _load, // AC5: 로딩 중 버튼 비활성화
                    icon: const Icon(Icons.download),
                    label: const Text('공지 불러오기'),
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  '요청 횟수: $_requestCount',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
          Expanded(child: Center(child: _body())),
        ],
      ),
    );
  }
}
