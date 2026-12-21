import 'package:flutter/material.dart';
import 'package:tutorial_acs/language_menu.dart';
import 'package:tutorial_acs/requests.dart';
import 'package:tutorial_acs/screen_partition.dart';
import 'package:tutorial_acs/screen_space.dart';
import 'package:tutorial_acs/translations.dart';
import 'package:tutorial_acs/tree.dart';

class RecentItem {
  final String id;
  final String type; // 'partition', 'space' or 'door'
  final String? spaceId;

  const RecentItem({
    required this.id,
    required this.type,
    this.spaceId,
  });
}

final List<RecentItem> recentItems = [];

void addRecent(RecentItem item) {
  recentItems.removeWhere((e) => e.id == item.id && e.type == item.type);
  recentItems.insert(0, item);
  if (recentItems.length > 3) {
    recentItems.removeLast();
  }
}

class ScreenRecents extends StatefulWidget {
  const ScreenRecents({super.key});

  @override
  State<ScreenRecents> createState() => _ScreenRecentsState();
}

class _ScreenRecentsState extends State<ScreenRecents> {
  late Future<List<dynamic>> _futureResolved;

  @override
  void initState() {
    super.initState();
    _futureResolved = _loadRecents();
  }

  void _refresh() {
    if (!mounted) return;
    setState(() {
      _futureResolved = _loadRecents();
    });
  }

  Future<List<dynamic>> _loadRecents() async {
    final List<dynamic> result = [];
    for (final item in List<RecentItem>.from(recentItems)) {
      if (item.type == 'door' && item.spaceId != null) {
        final Tree tree = await getTree(item.spaceId!);
        final doors = List<Door>.from(tree.root.children);
        final matches = doors.where((d) => d.id == item.id);
        if (matches.isNotEmpty) {
          result.add((item, matches.first, ''));
        }
      } else {
        final state = await _computeAreaState(item.id);
        result.add((item, null, state));
      }
    }
    return result;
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

  Color _stateColor(String state) {
    switch (state) {
      case 'locked':
        return Colors.grey;
      case 'unlocked':
        return Colors.green;
      case 'unlocked_shortly':
        return Colors.purple;
      case 'propped':
        return Colors.red;
      default:
        return Theme.of(context).colorScheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        title: Text(tr(context, 'recents')),
        actions: <Widget>[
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
      body: recentItems.isEmpty
          ? Center(child: Text(tr(context, 'no_recent_actions')))
          : FutureBuilder<List<dynamic>>(
              future: _futureResolved,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final items = snapshot.data!;
                return ListView.separated(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (context, i) {
                    final (RecentItem item, Door? door, String areaState) =
                        items[i];
                    if (door != null) {
                      return _buildDoorRow(door);
                    }
                    return _buildAreaRow(item, areaState);
                  },
                );
              },
            ),
    );
  }

  Widget _buildDoorRow(Door door) {
    return ListTile(
      leading: IconButton(
        icon: Icon(door.closed ? Icons.sensor_door : Icons.meeting_room),
        color: _stateColor(door.state),
        tooltip: door.closed
            ? tr(context, 'open_door')
            : tr(context, 'close_door'),
        onPressed: () async {
          await (door.closed ? openDoor(door) : closeDoor(door));
          _refresh();
        },
      ),
      title: Text(
        door.id,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(door.closed ? tr(context, 'closed') : tr(context, 'open')),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(tr(context, door.state)),
          const SizedBox(width: 8),
          IconButton(
            icon: Icon(door.state == 'locked' ? Icons.lock : Icons.lock_open),
            tooltip: door.state == 'locked'
                ? tr(context, 'unlock_door')
                : tr(context, 'lock_door'),
            onPressed: () async {
              await (door.state == 'locked'
                  ? unlockDoor(door)
                  : lockDoor(door));
              _refresh();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAreaRow(RecentItem item, String state) {
    final bool isPartition = item.type == 'partition';
    final bool isLocked = state == 'locked';
    return ListTile(
      leading: Icon(
        Icons.layers,
        color: isPartition
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.secondary,
      ),
      title: Text(
        item.id,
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
              await sendAreaRequest(item.id, isLocked ? 'unlock' : 'lock');
              _refresh();
            },
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
      onTap: () {
        Navigator.of(context)
            .push(
              MaterialPageRoute<void>(
                builder: (_) => isPartition
                    ? ScreenPartition(id: item.id)
                    : ScreenSpace(id: item.id),
              ),
            )
            .then((_) => _refresh());
      },
    );
  }
}
