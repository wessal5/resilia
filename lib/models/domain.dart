import 'package:uuid/uuid.dart';

class ActivityDomain {
  String id;
  String name;

  ActivityDomain({String? id, required this.name}) : id = id ?? Uuid().v4();

  factory ActivityDomain.fromJson(Map<String, dynamic> j) => ActivityDomain(id: j['id'], name: j['name']);
  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}
