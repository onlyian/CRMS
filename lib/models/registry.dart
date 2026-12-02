typedef Entry = Map<String, dynamic>;

class Registry {
  Registry(Entry json)
      : files = List<Entry>.from(json['files']),
        requests = List<Entry>.from(json['requests']),
        moves = List<Entry>.from(json['handovers']),
        people = List<Entry>.from(json['people']);
  final List<Entry> files, requests, moves, people;

  Entry? file(int id) => files.where((f) => f['id'] == id).firstOrNull;
  String person(dynamic id) => id == null ? 'Records office' :
      people.where((p) => p['id'] == id).firstOrNull?['name'] ?? 'Staff member #$id';
  Entry? pending(int id) => moves.where((m) => m['file_id'] == id && m['status'] == 'Pending').firstOrNull;
  String status(Entry f) => pending(f['id']) != null ? 'Pending handover'
      : f['holder'] == null ? 'In storage' : 'Issued';
}

String reference(Entry f) => "${f['number']} / ${f['year']}";
