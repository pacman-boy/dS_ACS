import 'package:flutter/material.dart';
import 'package:tutorial_acs/requests.dart';
import 'package:tutorial_acs/screen_space.dart';
import 'package:tutorial_acs/tree.dart';

class ScreenPartition extends StatefulWidget {
  final String id;

  const ScreenPartition({super.key, required this.id});

  @override
  State<ScreenPartition> createState() => _ScreenPartitionState();
}

class _ScreenPartitionState extends State<ScreenPartition> {
  late Future<Tree> futureTree;

  @override
  void initState() {
    super.initState();
    futureTree = getTree(widget.id);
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
              // it's like ListView.builder() but better because it includes a separator between items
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

  Widget _buildRow(Area area, int index) {
    assert(area is Partition || area is Space);
    if (area is Partition) {
      return ListTile(
        leading: Icon(Icons.layers, color: Theme.of(context).colorScheme.primary),
        title: Text(
          area.id,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _navigateDownPartition(area.id),
      );
    } else {
      return ListTile(
        leading: Icon(Icons.meeting_room, color: Theme.of(context).colorScheme.secondary),
        title: Text(
          area.id,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _navigateDownSpace(area.id),
      );
    }
  }

  void _refresh() async {
    futureTree = getTree(widget.id);
    setState(() {});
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
