/// Searchable multi-select picker for the apps a focus block covers.
///
/// The list comes from [BlockerApi.listLaunchablePackages], which on Android
/// queries launcher activities through the manifest's MAIN/LAUNCHER
/// `<queries>` intent (no `QUERY_ALL_PACKAGES`). Selected apps are shown first,
/// then alphabetically; each row is a checkbox at least 48dp tall.
library;

import 'package:material_ui/material_ui.dart';

import 'blocker_service.dart';

/// Picks blocked packages and returns them via `Navigator.pop`.
class AppPickerScreen extends StatefulWidget {
  const AppPickerScreen({
    super.key,
    required this.client,
    this.initialSelection = const <String>[],
  });

  /// Source of the installed-app list; a fake in widget tests.
  final BlockerApi client;

  /// Packages already chosen by the caller, kept selected on open.
  final List<String> initialSelection;

  @override
  State<AppPickerScreen> createState() => _AppPickerScreenState();
}

class _AppPickerScreenState extends State<AppPickerScreen> {
  List<LaunchableApp>? _apps;
  String? _error;
  String _query = '';
  late final Set<String> _selected = <String>{...widget.initialSelection};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_error != null) setState(() => _error = null);
    try {
      final apps = await widget.client.listLaunchablePackages();
      if (!mounted) return;
      setState(() => _apps = apps);
    } on BlockerException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } catch (error) {
      // A fake or an unexpected platform failure still needs a visible row.
      if (!mounted) return;
      setState(() => _error = '$error');
    }
  }

  /// Filtered by the search box, selected apps first, then A–Z by label.
  List<LaunchableApp> get _visible {
    final apps = _apps ?? const <LaunchableApp>[];
    final query = _query.trim().toLowerCase();
    final filtered = query.isEmpty
        ? apps
        : apps
              .where(
                (app) =>
                    app.label.toLowerCase().contains(query) ||
                    app.package.toLowerCase().contains(query),
              )
              .toList(growable: false);
    return <LaunchableApp>[...filtered]..sort((a, b) {
      final aSelected = _selected.contains(a.package);
      final bSelected = _selected.contains(b.package);
      if (aSelected != bSelected) return aSelected ? -1 : 1;
      final byLabel = a.label.toLowerCase().compareTo(b.label.toLowerCase());
      return byLabel != 0 ? byLabel : a.package.compareTo(b.package);
    });
  }

  String get _selectionLabel {
    final count = _selected.length;
    if (count == 0) return 'No apps selected';
    return '$count app${count == 1 ? '' : 's'} selected';
  }

  void _toggle(String package, bool? value) {
    setState(() {
      if (value ?? false) {
        _selected.add(package);
      } else {
        _selected.remove(package);
      }
    });
  }

  /// Chosen packages in the picker's own order, so the result is stable.
  List<String> _selectionInDisplayOrder() {
    final known = (_apps ?? const <LaunchableApp>[])
        .map((app) => app.package)
        .where(_selected.contains)
        .toList(growable: false);
    final unknown =
        _selected.where((package) => !known.contains(package)).toList()..sort();
    return <String>[...known, ...unknown];
  }

  void _done() => Navigator.of(context).pop(_selectionInDisplayOrder());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final apps = _visible;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose apps'),
        actions: [
          TextButton(
            key: const ValueKey('app-picker-done'),
            onPressed: _apps == null ? null : _done,
            child: const Text('Done'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              key: const ValueKey('app-picker-search'),
              onChanged: (value) => setState(() => _query = value),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search apps',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                _selectionLabel,
                key: const ValueKey('app-picker-selection-count'),
                style: theme.textTheme.bodySmall,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(child: _buildList(theme, apps)),
        ],
      ),
    );
  }

  Widget _buildList(ThemeData theme, List<LaunchableApp> apps) {
    final error = _error;
    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                error,
                key: const ValueKey('app-picker-error'),
                textAlign: TextAlign.center,
                style: TextStyle(color: theme.colorScheme.error),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                key: const ValueKey('app-picker-retry'),
                onPressed: _load,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }
    if (_apps == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (apps.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _query.trim().isEmpty
                ? 'No launchable apps found on this device.'
                : 'No apps match "${_query.trim()}".',
            key: const ValueKey('app-picker-empty'),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return ListView.builder(
      itemCount: apps.length,
      itemBuilder: (context, index) {
        final app = apps[index];
        return CheckboxListTile(
          key: ValueKey('app-picker-${app.package}'),
          value: _selected.contains(app.package),
          onChanged: (value) => _toggle(app.package, value),
          title: Text(app.label, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(
            app.package,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          controlAffinity: ListTileControlAffinity.leading,
        );
      },
    );
  }
}
