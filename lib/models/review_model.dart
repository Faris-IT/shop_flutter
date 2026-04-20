class Review {
  final String userId; // ✅ TAMBAHAN: ID user yang memberi review
  final String username;
  final double rating; // 1-5 (ubah dari int ke double untuk fleksibilitas)
  final String comment;
  final DateTime date; // ✅ TAMBAHAN: tanggal review

  Review({
    required this.userId,
    required this.username,
    required this.rating,
    required this.comment,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'username': username,
      'rating': rating,
      'comment': comment,
      'date': date.toIso8601String(),
    };
  }

  factory Review.fromMap(Map<String, dynamic> map) {
    return Review(
      userId: map['userId'] ?? '', // ✅ fallback biar aman
      username: map['username'],
      rating: (map['rating'] is int) 
          ? (map['rating'] as int).toDouble() 
          : map['rating'].toDouble(),
      comment: map['comment'],
      date: map['date'] != null 
          ? DateTime.parse(map['date']) 
          : DateTime.now(),
    );
  }

  // ✅ Method helper untuk membuat review baru dengan tanggal sekarang
  factory Review.create({
    required String userId,
    required String username,
    required double rating,
    required String comment,
  }) {
    return Review(
      userId: userId,
      username: username,
      rating: rating,
      comment: comment,
      date: DateTime.now(),
    );
  }

  // ✅ Method untuk mengcopy review dengan data baru
  Review copyWith({
    String? userId,
    String? username,
    double? rating,
    String? comment,
    DateTime? date,
  }) {
    return Review(
      userId: userId ?? this.userId,
      username: username ?? this.username,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      date: date ?? this.date,
    );
  }
}