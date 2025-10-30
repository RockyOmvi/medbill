class SyncStatus {
  final bool isSynced;
  final DateTime? lastSyncTime;
  final bool pendingChanges;

  SyncStatus({
    required this.isSynced,
    this.lastSyncTime,
    required this.pendingChanges,
  });

  Map<String, dynamic> toJson() => {
    'isSynced': isSynced,
    'lastSyncTime': lastSyncTime?.toIso8601String(),
    'pendingChanges': pendingChanges,
  };

  factory SyncStatus.fromJson(Map<String, dynamic> json) => SyncStatus(
    isSynced: json['isSynced'] as bool,
    lastSyncTime: json['lastSyncTime'] != null 
      ? DateTime.parse(json['lastSyncTime'] as String)
      : null,
    pendingChanges: json['pendingChanges'] as bool,
  );
}