class PlatformNotificationEntity {
  const PlatformNotificationEntity({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.isRead,
    this.typeLabel,
    this.imageUrl,
    this.createdAt,
    this.readAt,
  });

  final int id;
  final String type;
  final String? typeLabel;
  final String title;
  final String message;
  final String? imageUrl;
  final bool isRead;
  final DateTime? createdAt;
  final DateTime? readAt;

  PlatformNotificationEntity copyWith({
    bool? isRead,
    DateTime? readAt,
  }) {
    return PlatformNotificationEntity(
      id: id,
      type: type,
      typeLabel: typeLabel,
      title: title,
      message: message,
      imageUrl: imageUrl,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
      readAt: readAt ?? this.readAt,
    );
  }
}
