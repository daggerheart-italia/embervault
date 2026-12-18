import 'package:flutter/foundation.dart';

/// One reversible canvas edit. [undo] and [redo] run in stack order, so each
/// can assume the database is in the state the command left it.
class CanvasCommand {
  const CanvasCommand({required this.undo, required this.redo});
  final Future<void> Function() undo;
  final Future<void> Function() redo;
}

/// In-memory undo/redo for one Canvas session (ADR-014). Pushing a new command
/// clears the redo stack; the oldest entries are dropped past [limit].
class CanvasHistory extends ChangeNotifier {
  CanvasHistory({this.limit = 100});

  final int limit;
  final _undo = <CanvasCommand>[];
  final _redo = <CanvasCommand>[];
  bool _busy = false;
  bool _disposed = false;

  bool get canUndo => _undo.isNotEmpty;
  bool get canRedo => _redo.isNotEmpty;

  void push(CanvasCommand command) {
    if (_disposed) return;
    _undo.add(command);
    if (_undo.length > limit) _undo.removeAt(0);
    _redo.clear();
    notifyListeners();
  }

  Future<void> undo() => _step(_undo, _redo, (c) => c.undo());
  Future<void> redo() => _step(_redo, _undo, (c) => c.redo());

  // Ignores re-entrant calls so a fast double key press cannot interleave two
  // commands.
  Future<void> _step(
    List<CanvasCommand> from,
    List<CanvasCommand> to,
    Future<void> Function(CanvasCommand) run,
  ) async {
    if (_disposed || _busy || from.isEmpty) return;
    _busy = true;
    try {
      final command = from.last;
      await run(command);
      from.removeLast();
      to.add(command);
    } finally {
      _busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
