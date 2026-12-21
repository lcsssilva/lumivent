part of 'bootstrap_failure_app.dart';

class _BootstrapFailureAppState extends State<BootstrapFailureApp> {
  String? _openError;

  @override
  void initState() {
    super.initState();
    final reveal = widget.revealWindow;
    if (reveal != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => unawaited(_reveal(reveal)),
      );
    }
  }

  Future<void> _reveal(Future<void> Function() reveal) async {
    try {
      await reveal();
    } on Object catch (error, stack) {
      stderr.writeln('Lumivent could not show the failure window: $error');
      stderr.writeln(stack);
    }
  }

  Future<void> _openConfigFolder() async {
    String? error;
    try {
      await Process.start('xdg-open', [
        widget.configDir.path,
      ], mode: ProcessStartMode.detached);
    } on Object catch (failure) {
      error = '$failure';
    }
    if (!mounted) return;
    setState(() => _openError = error);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings.shell;
    return MaterialApp(
      locale: widget.strings.locale,
      home: Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Padding(
              padding: const EdgeInsets.all(WeSizes.unit * 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Builder(
                    builder: (context) => Text(
                      s.startupFailedTitle,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  const SizedBox(height: WeSizes.unit * 2),
                  Text(s.startupFailedHint),
                  const SizedBox(height: WeSizes.unit * 1.5),
                  SelectableText('${widget.error}'),
                  const SizedBox(height: WeSizes.unit * 2),
                  Text(s.configurationAt(widget.configDir.path)),
                  if (_openError case final error?) ...[
                    const SizedBox(height: WeSizes.unit),
                    SelectableText(s.openFolderFailed(error)),
                  ],
                  const SizedBox(height: WeSizes.unit * 2.5),
                  FilledButton(
                    onPressed: _openConfigFolder,
                    child: Text(s.openConfigurationFolder),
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
