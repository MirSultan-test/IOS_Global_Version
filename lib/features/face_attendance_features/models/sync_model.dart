class SyncModel {
  final int? id;
  final String operation;
  final String tableName;
  final String recordId;
  final String? macId;
  final String payload;

  SyncModel({
    this.id,
    required this.operation,
    required this.tableName,
    required this.recordId,
    this.macId,
    required this.payload,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'operation': operation,
      'table_name': tableName,
      'record_id': recordId,
      'macId': macId,
      'payload': payload,
    };
  }

  factory SyncModel.fromMap(Map<String, dynamic> map) {
    return SyncModel(
      id: map['id'],
      operation: map['operation'],
      tableName: map['table_name'],
      recordId: map['record_id'].toString(),
      macId: map['macId'],
      payload: map['payload'] ?? null,
    );
  }
}
