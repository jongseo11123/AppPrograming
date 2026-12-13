import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// 화면 맨 위의 뒤로 가기 줄.
class TopBar extends StatelessWidget {
  const TopBar({super.key, this.backLabel = '뒤로', this.action});

  final String backLabel;

  /// 오른쪽 끝에 놓는 버튼 (예: 정보 수정).
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            IconButton(
              tooltip: backLabel,
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back, color: AppColors.ink),
            ),
            const Spacer(),
            ?action,
          ],
        ),
      ),
    );
  }
}

/// 화면마다 하나뿐인 파란 주 버튼.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.onInk,
        minimumSize: const Size.fromHeight(AppSize.control),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSize.radius),
        ),
        textStyle: AppText.button.copyWith(fontFamily: 'SUIT'),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 22), const SizedBox(width: 6)],
          Flexible(child: Text(label, textAlign: TextAlign.center)),
        ],
      ),
    );
  }
}

/// 덜 중요한 선택에 쓰는 테두리 버튼.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.ink,
        minimumSize: const Size.fromHeight(AppSize.control),
        side: const BorderSide(color: AppColors.ink, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSize.radius),
        ),
        textStyle: AppText.button.copyWith(fontFamily: 'SUIT'),
      ),
      child: Text(label),
    );
  }
}

/// 화면 아래에 붙는 버튼 자리.
class BottomAction extends StatelessWidget {
  const BottomAction({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSize.page, 8, AppSize.page, 16),
        child: child,
      ),
    );
  }
}

/// 입력 칸 위의 이름표. 오류가 있으면 옆에 함께 적는다.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key, this.error});

  final String text;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Wrap(
        spacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(text, style: AppText.label),
          if (error != null)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 16,
                  color: AppColors.danger,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    error!,
                    style: AppText.label.copyWith(color: AppColors.danger),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// 밑줄 탭 (운동 / 식단 / 수업). 폭을 똑같이 나눠 가지고, 고른 탭 아래에 파란 줄이 그어진다.
class PickRow extends StatelessWidget {
  const PickRow({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < labels.length; i++) Expanded(child: _pick(i)),
      ],
    );
  }

  Widget _pick(int i) {
    final on = i == index;
    return Semantics(
      button: true,
      selected: on,
      child: InkWell(
        onTap: () => onChanged(i),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: on ? AppColors.accent : AppColors.ground,
                width: 4,
              ),
            ),
          ),
          child: Text(
            labels[i],
            style: AppText.title.copyWith(
              color: on ? AppColors.ink : AppColors.sub,
              fontWeight: on ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

/// 2칸 격자로 놓은 선택 칸 (목표, 끼니).
class PickGrid extends StatelessWidget {
  const PickGrid({
    super.key,
    required this.labels,
    required this.selected,
    required this.onPick,
  });

  final List<String> labels;
  final String? selected;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < labels.length; i += 2)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
            child: Row(
              children: [
                for (var j = i; j < i + 2 && j < labels.length; j++) ...[
                  if (j > i) const SizedBox(width: 8),
                  Expanded(child: _cell(labels[j])),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _cell(String label) {
    final on = label == selected;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSize.radius - 2),
      side: BorderSide(color: on ? AppColors.ink : AppColors.edge, width: 1.5),
    );
    return Semantics(
      button: true,
      selected: on,
      child: Material(
        color: on ? AppColors.ink : AppColors.ground,
        shape: shape,
        child: InkWell(
          onTap: () => onPick(label),
          customBorder: shape,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (on) ...[
                    const Icon(Icons.check, size: 18, color: AppColors.onInk),
                    const SizedBox(width: 4),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: AppText.row.copyWith(
                        fontSize: 16,
                        color: on ? AppColors.onInk : AppColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class Hairline extends StatelessWidget {
  const Hairline({super.key});

  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, thickness: 1, color: AppColors.line);
}

/// 내용이 없을 때의 안내. 아이콘 없이 두 줄 글로만.
class EmptyNote extends StatelessWidget {
  const EmptyNote({super.key, required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSize.page, 32, AppSize.page, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppText.title),
          const SizedBox(height: 6),
          Text(body, style: AppText.body.copyWith(color: AppColors.sub)),
        ],
      ),
    );
  }
}

/// 되돌릴 수 없는 일을 하기 전에 한 번 더 묻는다. 확인을 누르면 true.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: AppColors.ground,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSize.radius * 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSize.page),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: AppText.title),
            const SizedBox(height: 8),
            Text(body, style: AppText.body.copyWith(color: AppColors.sub)),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: '취소',
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.danger,
                      foregroundColor: AppColors.onInk,
                      minimumSize: const Size.fromHeight(AppSize.control),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSize.radius),
                      ),
                      textStyle: AppText.button.copyWith(fontFamily: 'SUIT'),
                    ),
                    child: Text(confirmLabel),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return ok ?? false;
}
