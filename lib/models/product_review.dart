import 'package:cloud_firestore/cloud_firestore.dart';

class ProductReview {
  final String id;
  final String productId;
  final String userId;
  final String userName;
  final String userEmail;
  final int rating; // 1-5 stars
  final String comment;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isVerifiedPurchase; // Only users who bought can review
  final String? orderId; // Reference to order if verified purchase

  ProductReview({
    required this.id,
    required this.productId,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.rating,
    required this.comment,
    required this.createdAt,
    required this.updatedAt,
    this.isVerifiedPurchase = false,
    this.orderId,
  });

  factory ProductReview.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ProductReview(
      id: doc.id,
      productId: data['productId'] ?? '',
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      userEmail: data['userEmail'] ?? '',
      rating: data['rating'] ?? 1,
      comment: data['comment'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      isVerifiedPurchase: data['isVerifiedPurchase'] ?? false,
      orderId: data['orderId'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'productId': productId,
      'userId': userId,
      'userName': userName,
      'userEmail': userEmail,
      'rating': rating,
      'comment': comment,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'isVerifiedPurchase': isVerifiedPurchase,
      'orderId': orderId,
    };
  }

  ProductReview copyWith({
    String? id,
    String? productId,
    String? userId,
    String? userName,
    String? userEmail,
    int? rating,
    String? comment,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isVerifiedPurchase,
    String? orderId,
  }) {
    return ProductReview(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isVerifiedPurchase: isVerifiedPurchase ?? this.isVerifiedPurchase,
      orderId: orderId ?? this.orderId,
    );
  }
}

class ProductRatingSummary {
  final double averageRating;
  final int totalReviews;
  final Map<int, int> ratingCounts; // {5: 10, 4: 5, 3: 2, 2: 1, 1: 0}

  ProductRatingSummary({
    required this.averageRating,
    required this.totalReviews,
    required this.ratingCounts,
  });

  factory ProductRatingSummary.empty() {
    return ProductRatingSummary(
      averageRating: 0.0,
      totalReviews: 0,
      ratingCounts: {5: 0, 4: 0, 3: 0, 2: 0, 1: 0},
    );
  }

  factory ProductRatingSummary.fromReviews(List<ProductReview> reviews) {
    if (reviews.isEmpty) {
      return ProductRatingSummary.empty();
    }

    final ratingCounts = <int, int>{5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    double totalRating = 0.0;

    for (final review in reviews) {
      ratingCounts[review.rating] = (ratingCounts[review.rating] ?? 0) + 1;
      totalRating += review.rating;
    }

    final averageRating = totalRating / reviews.length;

    return ProductRatingSummary(
      averageRating: averageRating,
      totalReviews: reviews.length,
      ratingCounts: ratingCounts,
    );
  }
}