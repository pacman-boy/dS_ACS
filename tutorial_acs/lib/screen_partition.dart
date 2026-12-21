import 'dart:convert' as convert;
import 'package:flutter/material.dart';
import 'package:tutorial_acs/language_menu.dart';
import 'package:tutorial_acs/recents.dart';
import 'package:tutorial_acs/requests.dart';
import 'package:tutorial_acs/screen_propped.dart';
import 'package:tutorial_acs/screen_space.dart';
import 'package:tutorial_acs/translations.dart';
import 'package:tutorial_acs/tree.dart';

class ScreenPartition extends StatefulWidget {
  final String id;

  const ScreenPartition({super.key, required this.id});

  @override
  State<ScreenPartition> createState() => _ScreenPartitionState();
}

class _ScreenPartitionState extends State<ScreenPartition> {
  late Future<Tree> futureTree;
  final Map<String, String> _areaStates = {};

  @override
  void initState() {
    super.initState();
    futureTree = _loadTreeAndStates();
  }

  Future<Tree> _loadTreeAndStates() async {
    final Tree tree = await getTree(widget.id);
    final Map<String, String> newStates = {};
    for (final Area child in tree.root.children) {
      newStates[child.id] = await _computeAreaState(child.id);
    }
    _areaStates
      ..clear()
      ..addAll(newStates);
    return tree;
  }

  Future<String> _computeAreaState(String areaId) async {
    final List<Door> doors = await _getDoorsRecursive(areaId);
    if (doors.isEmpty) return '';
    if (doors.every((d) => d.state == 'locked')) return 'locked';
    if (doors.every((d) => d.state == 'unlocked')) return 'unlocked';
    return 'mixed';
  }

  Future<List<Door>> _getDoorsRecursive(String areaId) async {
    final Tree tree = await getTree(areaId);
    if (tree.root is Space) {
      return List<Door>.from(tree.root.children);
    }
    final List<Door> doors = [];
    for (final Area child in tree.root.children) {
      doors.addAll(await _getDoorsRecursive(child.id));
    }
    return doors;
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    return FutureBuilder<Tree>(
      future: futureTree,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
              title: Text(snapshot.data!.root.id),
              actions: <Widget>[
                IconButton(
                  icon: const Icon(Icons.history),
                  tooltip: tr(context, 'recents'),
                  onPressed: () {
                    Navigator.of(context)
                        .push(
                          MaterialPageRoute<void>(
                            builder: (_) => const ScreenRecents(),
                          ),
                        )
                        .then((_) => _refresh());
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.error_outline),
                  tooltip: tr(context, 'propped_doors'),
                  onPressed: () {
                    Navigator.of(context)
                        .push(
                          MaterialPageRoute<void>(
                            builder: (_) => const ScreenPropped(),
                          ),
                        )
                        .then((_) => _refresh());
                  },
                ),
                const LanguageMenuButton(),
                IconButton(
                  icon: const Icon(Icons.home),
                  tooltip: tr(context, 'go_home'),
                  onPressed: () {
                    while (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    }
                  },
                ),
              ],
            ),
            body: Stack(
              children: [
                ListView.separated(
                  // it's like ListView.builder() but better because it includes a separator between items
                  padding: const EdgeInsets.all(16.0),
                  itemCount: snapshot.data!.root.children.length,
                  itemBuilder: (BuildContext context, int i) =>
                      _buildRow(snapshot.data!.root.children[i], i),
                  separatorBuilder: (BuildContext context, int index) =>
                      const Divider(),
                ),
                snapshot.connectionState != ConnectionState.done
                    ? Positioned(
                        top: screenSize.height * 0.3,
                        left: screenSize.width * 0.4,
                        child: SizedBox(
                          height: MediaQuery.of(context).size.height / 4,
                          width: MediaQuery.of(context).size.width / 4,
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
                      )
                    : Container(),
              ],
            ),
          );
        } else if (snapshot.hasError) {
          return Text("${snapshot.error}");
        }
        // By default, show a progress indicator
        return Container(
          height: MediaQuery.of(context).size.height,
          color: Colors.white,
          child: const Center(
            child: CircularProgressIndicator(),
          ),
        );
      },
    );
  }

  Widget _buildRow(Area area, int index) {
    assert(area is Partition || area is Space);
    final bool isPartition = area is Partition;
    final String state = _areaStates[area.id] ?? '';
    final bool isLocked = state == 'locked';
    return ListTile(
      leading: Icon(
        Icons.layers,
        color: isPartition
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.secondary,
      ),
      title: Text(
        area.id,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(tr(context, state)),
          const SizedBox(width: 8),
          IconButton(
            icon: Icon(isLocked ? Icons.lock : Icons.lock_open),
            tooltip: isLocked ? tr(context, 'unlock') : tr(context, 'lock'),
            onPressed: () async {
              final String action = isLocked ? 'unlock' : 'lock';
              final response = await sendAreaRequest(area.id, action);
              addRecent(
                RecentItem(
                  id: area.id,
                  type: isPartition ? 'partition' : 'space',
                ),
              );
              _showAreaErrors(response.body, action);
              _refresh();
            },
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
      onTap: () => isPartition
          ? _navigateDownPartition(area.id)
          : _navigateDownSpace(area.id),
    );
  }

  void _showAreaErrors(String body, String action) {
    if (!mounted) return; // evitar que se muestre el error antes de que carque la pantalla
    final Map<String, dynamic> decoded = convert.jsonDecode(body);
    final List<dynamic> requestsDoors = decoded['requestsDoors'] ?? [];
    final String expectedState = action == 'lock' ? 'locked' : 'unlocked';
    final List<String> failed = [];
    for (final door in requestsDoors) {
      if (door['state'] != expectedState) {
        final String detail = door['closed'] == false
            ? tr(context, 'open')
            : tr(context, door['state']);
        failed.add('${door['doorId']} ($detail)');
      }
    }
    if (failed.isNotEmpty) {
      final String prefix = action == 'lock'
          ? tr(context, 'cannot_lock_area')
          : tr(context, 'cannot_unlock_area');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$prefix ${failed.join(', ')}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _refresh() {
    if (!mounted) return;
    setState(() {
      futureTree = _loadTreeAndStates();
    });
  }

  void _navigateDownPartition(String childId) {
    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            builder: (context) => ScreenPartition(id: childId),
          ),
        )
        .then((_) {
          _refresh();
        });
  }

  void _navigateDownSpace(String childId) {
    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            builder: (context) => ScreenSpace(id: childId),
          ),
        )
        .then((_) {
          _refresh();
        });
  }
}
