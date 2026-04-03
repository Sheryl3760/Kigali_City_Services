import 'package:cloud_firestore/cloud_firestore.dart';

class ServiceListing {
  final String id;
  final String name;
  final String category;
  final String address;
  final String contactNumber;
  final String description;
  final double latitude;
  final double longitude;
  final double rating;
  final int reviewCount;
  final double distanceKm;
  final String? imageUrl;
  final String createdBy;
  final DateTime timestamp;
  bool isBookmarked;

  ServiceListing({
    required this.id,
    required this.name,
    required this.category,
    required this.address,
    required this.contactNumber,
    required this.description,
    required this.latitude,
    required this.longitude,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.distanceKm = 0.0,
    this.imageUrl,
    required this.createdBy,
    required this.timestamp,
    this.isBookmarked = false,
  });

  factory ServiceListing.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ServiceListing(
      id: doc.id,
      name: data['name'] ?? '',
      category: data['category'] ?? 'Other',
      address: data['address'] ?? '',
      contactNumber: data['contactNumber'] ?? '',
      description: data['description'] ?? '',
      latitude: (data['latitude'] ?? -1.9706).toDouble(),
      longitude: (data['longitude'] ?? 30.1044).toDouble(),
      rating: (data['rating'] ?? 0.0).toDouble(),
      reviewCount: (data['reviewCount'] ?? 0),
      imageUrl: data['imageUrl'],
      createdBy: data['createdBy'] ?? '',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'category': category,
      'address': address,
      'contactNumber': contactNumber,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'rating': rating,
      'reviewCount': reviewCount,
      'imageUrl': imageUrl,
      'createdBy': createdBy,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }

  ServiceListing copyWith({
    String? id,
    String? name,
    String? category,
    String? address,
    String? contactNumber,
    String? description,
    double? latitude,
    double? longitude,
    double? rating,
    int? reviewCount,
    double? distanceKm,
    String? imageUrl,
    String? createdBy,
    DateTime? timestamp,
    bool? isBookmarked,
  }) {
    return ServiceListing(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      address: address ?? this.address,
      contactNumber: contactNumber ?? this.contactNumber,
      description: description ?? this.description,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      distanceKm: distanceKm ?? this.distanceKm,
      imageUrl: imageUrl ?? this.imageUrl,
      createdBy: createdBy ?? this.createdBy,
      timestamp: timestamp ?? this.timestamp,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }
}

class ReviewModel {
  final String id;
  final String authorName;
  final String content;
  final double rating;
  final String timeAgo;
  final String userId;

  ReviewModel({
    required this.id,
    required this.authorName,
    required this.content,
    required this.rating,
    required this.timeAgo,
    this.userId = '',
  });

  factory ReviewModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final ts = (data['timestamp'] as Timestamp?)?.toDate();
    final diff = ts != null ? DateTime.now().difference(ts) : Duration.zero;
    String ago = 'just now';
    if (diff.inDays > 0) {
      ago = '${diff.inDays}d ago';
    } else if (diff.inHours > 0) {
      ago = '${diff.inHours}h ago';
    } else if (diff.inMinutes > 0) {
      ago = '${diff.inMinutes}m ago';
    }
    return ReviewModel(
      id: doc.id,
      authorName: data['authorName'] ?? 'Anonymous',
      content: data['content'] ?? '',
      rating: (data['rating'] ?? 0.0).toDouble(),
      timeAgo: ago,
      userId: data['userId'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() => {
        'authorName': authorName,
        'content': content,
        'rating': rating,
        'userId': userId,
        'timestamp': Timestamp.now(),
      };
}

class UserProfile {
  final String uid;
  final String name;
  final String email;
  final DateTime createdAt;

  UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.createdAt,
  });

  factory UserProfile.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserProfile(
      uid: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'uid': uid,
        'name': name,
        'email': email,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}

const List<String> kCategories = [
  'All',
  'Cafés',
  'Restaurants',
  'Hospitals',
  'Pharmacies',
  'Police Stations',
  'Libraries',
  'Parks',
  'Tourist Spots',
];

const Map<String, String> kCategoryIcons = {
  'All': '🗺️',
  'Cafés': '☕',
  'Restaurants': '🍽️',
  'Hospitals': '🏥',
  'Pharmacies': '💊',
  'Police Stations': '🚔',
  'Libraries': '📚',
  'Parks': '🌿',
  'Tourist Spots': '📸',
};
