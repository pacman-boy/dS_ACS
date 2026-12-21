import 'package:flutter/material.dart';
import 'package:tutorial_acs/language_menu.dart';
import 'package:tutorial_acs/requests.dart';
import 'package:tutorial_acs/translations.dart';
import 'package:tutorial_acs/tree.dart';

class ScreenPropped extends StatefulWidget {
  const ScreenPropped({super.key});

  @override
  State<ScreenPropped> createState() => _ScreenProppedState();
}

class _ScreenProppedState extends State<ScreenPropped> {
  late Future<List<Door>> _futurePropped;

  @override
  void initState() {
    super.initState();
    _futurePropped = getProppedDoors();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        title: Text(tr(context, 'propped_doors')),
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
      body: FutureBuilder<List<Door>>(
        future: _futurePropped,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final doors = snapshot.data!;
          if (doors.isEmpty) {
            return Center(child: Text(tr(context, 'no_propped_doors')));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16.0),
            itemCount: doors.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, i) {
              final door = doors[i];
              return ListTile(
                leading: const Icon(Icons.meeting_room, color: Colors.red),
                title: Text(
                  door.id,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  door.closed ? tr(context, 'closed') : tr(context, 'open'),
                ),
                trailing: Text(tr(context, door.state)),
              );
            },
          );
        },
      ),
    );
  }
}
