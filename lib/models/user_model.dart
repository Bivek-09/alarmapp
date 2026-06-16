enum QuizType { biblical, secular }
enum QuizDifficulty { easy, medium, hard }

class UserModel {
  final String uid;
  final String? email;
  final String? displayName;
  final String? photoURL;
  final QuizType quizType;
  final QuizDifficulty difficulty;
  final String? profileImagePath;
  final String language;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    this.email,
    this.displayName,
    this.photoURL,
    this.quizType = QuizType.secular,
    this.difficulty = QuizDifficulty.easy,
    this.profileImagePath,
    this.language = 'en',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'email': email,
    'displayName': displayName,
    'photoURL': photoURL,
    'quizType': quizType.index,
    'difficulty': difficulty.index,
    'profileImagePath': profileImagePath,
    'language': language,
    'createdAt': createdAt.toIso8601String(),
  };

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
    uid: map['uid'] as String,
    email: map['email'] as String?,
    displayName: map['displayName'] as String?,
    photoURL: map['photoURL'] as String?,
    quizType: QuizType.values[map['quizType'] as int? ?? 1],
    difficulty: QuizDifficulty.values[map['difficulty'] as int? ?? 0],
    profileImagePath: map['profileImagePath'] as String?,
    language: map['language'] as String? ?? 'en',
    createdAt: DateTime.parse(map['createdAt'] as String? ?? DateTime.now().toIso8601String()),
  );

  UserModel copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? photoURL,
    QuizType? quizType,
    QuizDifficulty? difficulty,
    String? profileImagePath,
    String? language,
  }) => UserModel(
    uid: uid ?? this.uid,
    email: email ?? this.email,
    displayName: displayName ?? this.displayName,
    photoURL: photoURL ?? this.photoURL,
    quizType: quizType ?? this.quizType,
    difficulty: difficulty ?? this.difficulty,
    profileImagePath: profileImagePath ?? this.profileImagePath,
    language: language ?? this.language,
    createdAt: createdAt,
  );
}