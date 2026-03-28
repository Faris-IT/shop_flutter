class Review {
  final String username;
  final int rating; // 1-5
  final String comment;

  Review({
    required this.username,
    required this.rating,
    required this.comment,
  });

  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'rating': rating,
      'comment': comment,
    };
  }

  factory Review.fromMap(Map<String, dynamic> map) {
    return Review(
      username: map['username'],
      rating: map['rating'],
      comment: map['comment'],
    );
  }
}