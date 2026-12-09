import 'package:material_ui/material_ui.dart';

import '../../core/constants/theme.dart';
import '../../core/i18n/strings.dart';
import '../../core/models/child_profile.dart';
import '../../core/services/app_state.dart';

/// Create a child profile: nickname and birth month only.
class ProfileForm extends StatefulWidget {
  const ProfileForm({super.key, this.onSaved});
  final VoidCallback? onSaved;
  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  final _name = TextEditingController();
  late int _year;
  late int _month;
  int _avatar = 0;
  String? _nameError;
  String? _dateError;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final now = AppScope.of(context).clock();
    _year = now.year - 3;
    _month = now.month;
  }

  Future<void> _save() async {
    final app = AppScope.of(context);
    final now = app.clock();
    setState(() {
      _nameError = _name.text.trim().isEmpty ? app.s.nicknameError : null;
      _dateError = (_year > now.year || (_year == now.year && _month > now.month)) ? app.s.birthError : null;
    });
    if (_nameError != null || _dateError != null) return;
    await app.addProfile(_name.text, _year, _month, avatar: _avatar);
    widget.onSaved?.call();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = app.s;
    final now = app.clock();
    final months = app.lang == 'en' ? monthNamesEn : monthNamesMs;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(s.pickAvatar, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (i, e) in ChildProfile.avatars.indexed)
              GestureDetector(
                key: Key('avatar-$i'),
                onTap: () => setState(() => _avatar = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == _avatar ? KK.terracotta.withValues(alpha: 0.25) : Colors.white70,
                    shape: BoxShape.circle,
                    border: Border.all(color: i == _avatar ? KK.terracotta : Colors.transparent, width: 3),
                  ),
                  child: Text(e, style: const TextStyle(fontSize: 30)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('nickname'),
          controller: _name,
          maxLength: 20,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: s.nickname, helperText: s.nicknameHelp, errorText: _nameError),
        ),
        const SizedBox(height: 12),
        Text(s.birthMonth, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 6),
        Row(children: [
          Expanded(
            child: DropdownButtonFormField<int>(
              key: const Key('birth-month'),
              initialValue: _month,
              items: [for (var m = 1; m <= 12; m++) DropdownMenuItem(value: m, child: Text(months[m - 1]))],
              onChanged: (v) => setState(() => _month = v ?? _month),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonFormField<int>(
              key: const Key('birth-year'),
              initialValue: _year,
              items: [for (var y = now.year; y >= now.year - 12; y--) DropdownMenuItem(value: y, child: Text('$y'))],
              onChanged: (v) => setState(() => _year = v ?? _year),
            ),
          ),
        ]),
        if (_dateError != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(_dateError!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        const SizedBox(height: 24),
        FilledButton(key: const Key('save-profile'), onPressed: _save, child: Text(s.save)),
      ],
    );
  }
}
