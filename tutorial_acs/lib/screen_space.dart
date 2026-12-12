import 'dart:async';
import 'package:flutter/material.dart';
import 'package:tutorial_acs/requests.dart';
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
                  icon: const Icon(Icons.home),
                  onPressed: () {
                    while (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    }
                  },
                ),
                // TODO other actions
              ],
            ),
            body: ListView.separated(
              padding: const EdgeInsets.all(16.0),
              itemCount: snapshot.data!.root.children.length,
              itemBuilder: (BuildContext context, int i) =>
                  _buildRow(snapshot.data!.root.children[i], i),
              separatorBuilder: (BuildContext context, int index) =>
                  const Divider(),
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
      leading: Icon(
        Icons.sensor_door,
        color: _stateColor(door.state),
      ),
      title: Text(
        door.id,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      trailing: Text(door.state),
    );
  }
}
