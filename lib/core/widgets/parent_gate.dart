import 'package:material_ui/material_ui.dart';

import '../services/app_state.dart';
import '../utils/parent_gate_logic.dart';

/// Shows the maths question (UR-06). Resolves true only on a correct answer.
Future<bool> showParentGate(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (_) => const _GateDialog(),
  );
  return ok ?? false;
}

class _GateDialog extends StatefulWidget {
  const _GateDialog();
  @override
  State<_GateDialog> createState() => _GateDialogState();
}

class _GateDialogState extends State<_GateDialog> {
  MathQuestion _q = MathQuestion.random();
  final _ctrl = TextEditingController();
  String? _error;

  void _submit() {
    if (_q.check(_ctrl.text)) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _q = MathQuestion.random();
        _ctrl.clear();
        _error = AppScope.of(context).s.gateWrong;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = app.s;
    return AlertDialog(
      title: Text(s.gateTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_q.text(app.lang), key: const Key('gate-question'), style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          TextField(
            key: const Key('gate-answer'),
            controller: _ctrl,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: InputDecoration(helperText: s.gateHelp, errorText: _error),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(s.close)),
        FilledButton(onPressed: _submit, child: Text(s.enter)),
      ],
    );
  }
}
