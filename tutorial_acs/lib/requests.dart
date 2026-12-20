import 'dart:convert' as convert;
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'tree.dart';

const String BASE_URL = "http://localhost:8080";
final DateFormat DATEFORMATTER = DateFormat("yyyy-MM-dd'T'HH:mm");

Future<http.Response> sendRequest(Uri uri) async {
  return http.get(uri).then((http.Response response) {
    if (response.statusCode == 200) {
      print("statusCode=${response.statusCode}");
      print(response.body);
      // If the server did return a 200 OK response, then parse the JSON.
    } else {
      // If the server did not return a 200 OK response, then throw an exception.
      print("statusCode=${response.statusCode}");
      throw Exception('failed to get answer to request $uri');
    }
    return response;
  });
}

Future<Tree> getTree(String areaId) async {
  Uri uri = Uri.parse("$BASE_URL/get_children?$areaId");
  return sendRequest(uri).then((http.Response response) {
    Map<String, dynamic> decoded = convert.jsonDecode(response.body);
    return Tree(decoded);
  });
}

Future<http.Response> lockDoor(Door door) {
  return lockUnlockDoor(door, 'lock');
}

Future<http.Response> unlockDoor(Door door) {
  return lockUnlockDoor(door, 'unlock');
}

Future<http.Response> lockUnlockDoor(Door door, String action) {
  assert((action == 'lock') | (action == 'unlock'));
  return _sendDoorRequest(door, action);
}

Future<http.Response> openDoor(Door door) {
  return _sendDoorRequest(door, 'open');
}

Future<http.Response> closeDoor(Door door) {
  return _sendDoorRequest(door, 'close');
}

Future<http.Response> _sendDoorRequest(Door door, String action) {
  String strNow = DATEFORMATTER.format(DateTime.now());
  Uri uri = Uri.parse(
    "$BASE_URL/reader?credential=11343&action=$action"
    "&datetime=$strNow&doorId=${door.id}",
  );
  // credential 11343 corresponds to user Ana of Administrator group
  print('door ${door.id} is ${door.state}');
  print('$action ${door.id}, uri $uri');
  return sendRequest(uri);
}

Future<http.Response> sendAreaRequest(String areaId, String action) {
  assert((action == 'lock') | (action == 'unlock'));
  String strNow = DATEFORMATTER.format(DateTime.now());
  Uri uri = Uri.parse(
    "$BASE_URL/area?credential=11343&action=$action"
    "&datetime=$strNow&areaId=$areaId",
  );
  print('$action $areaId, uri $uri');
  return sendRequest(uri);
}

Future<List<Door>> getProppedDoors() async {
  Uri uri = Uri.parse("$BASE_URL/refresh");
  return sendRequest(uri).then((http.Response response) {
    Map<String, dynamic> decoded = convert.jsonDecode(response.body);
    List<Door> propped = [];
    for (Map<String, dynamic> d in decoded['doors']) {
      if (d['state'] == 'propped') {
        propped.add(Door(id: d['id'], state: d['state'], closed: d['closed']));
      }
    }
    return propped;
  });
}
