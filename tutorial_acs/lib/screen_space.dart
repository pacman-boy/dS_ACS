import 'dart:async';
import 'package:flutter/material.dart';
import 'package:tutorial_acs/language_menu.dart';
import 'package:tutorial_acs/recents.dart';
import 'package:tutorial_acs/requests.dart';
import 'package:tutorial_acs/screen_propped.dart';
import 'package:tutorial_acs/translations.dart';
import 'package:tutorial_acs/tree.dart';

class ScreenSpace extends StatefulWidget {
  final String id;

  const ScreenSpace({super.key, required this.id});

  @override
  State<ScreenSpace> createState() => _ScreenSpaceState();
}

class _ScreenSpaceState extends State<ScreenSpace> {
  late Future<Tree> futureTree;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    futureTree = getTree(widget.id);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _refresh();
    });
  }

  void _refresh() {
    if (!mounted) return;
    setState(() {
      futureTree = getTree(widget.id);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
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

  Widget _buildRow(Door door, int index) {
    return ListTile(
      leading: IconButton(
        icon: Icon(door.closed ? Icons.sensor_door : Icons.meeting_room),
        color: _stateColor(door.state),
        tooltip: door.closed
            ? tr(context, 'open_door')
            : tr(context, 'close_door'),
        onPressed: () async {
          await (door.closed ? openDoor(door) : closeDoor(door));
          addRecent(
            RecentItem(
              id: door.id,
              type: 'door',
              spaceId: widget.id,
            ),
          );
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
              await (door.state == 'locked' ? unlockDoor(door) : lockDoor(door));
              addRecent(
                RecentItem(
                  id: door.id,
                  type: 'door',
                  spaceId: widget.id,
                ),
              );
              _refresh();
            },
          ),
        ],
      ),
    );
  }
}
