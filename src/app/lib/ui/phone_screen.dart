import 'package:material_ui/material_ui.dart';

import '../core/model.dart';
import '../runtime/call_runtime.dart';

/// Displays the shared call snapshot and sends dial and hang-up intents.
class PhoneScreen extends StatefulWidget {
  const PhoneScreen({super.key, required this.title, required this.runtime});

  final String title;
  final CallRuntime runtime;

  @override
  State<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends State<PhoneScreen> {
  /// Draft destination, retained when the demo call ends.
  final _destination = TextEditingController();

  @override
  void dispose() {
    _destination.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title)),
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(24),
            children: [
              const Text('Demo mode · No SIP connection'),
              const SizedBox(height: 16),
              ValueListenableBuilder(
                valueListenable: widget.runtime,
                builder: (context, model, _) => _buildCallControls(model),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  /// Renders either the dial controls or the existing call.
  Widget _buildCallControls(CallModel model) {
    if (model.phase == CallPhase.idle) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (model.failed) const Text('Could not start the call. Try again.'),
          TextField(
            controller: _destination,
            decoration: const InputDecoration(
              labelText: 'Number or SIP address',
            ),
            textInputAction: TextInputAction.go,
            onSubmitted: _dial,
          ),
          const SizedBox(height: 16),
          ValueListenableBuilder(
            valueListenable: _destination,
            builder: (context, draft, _) => FilledButton.icon(
              icon: const Icon(Icons.call),
              onPressed: draft.text.trim().isEmpty
                  ? null
                  : () => _dial(draft.text),
              label: const Text('Call'),
            ),
          ),
        ],
      );
    }

    final status = switch (model.phase) {
      CallPhase.dialing => 'Calling…',
      CallPhase.connected => 'Connected',
      CallPhase.ending =>
        model.failed ? 'Could not end the call. Try again.' : 'Ending…',
      CallPhase.idle => '',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(model.target, style: Theme.of(context).textTheme.headlineSmall),
        Semantics(liveRegion: true, child: Text(status)),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: model.canEnd
              ? () => widget.runtime.dispatch(const EndRequested())
              : null,
          icon: const Icon(Icons.call_end),
          label: Text(model.phase == CallPhase.dialing ? 'Cancel' : 'End call'),
        ),
      ],
    );
  }

  /// Sends the same call intent for button and keyboard input.
  void _dial(String target) {
    if (target.trim().isEmpty) return;
    FocusManager.instance.primaryFocus?.unfocus();
    widget.runtime.dispatch(DialRequested(target));
  }
}
