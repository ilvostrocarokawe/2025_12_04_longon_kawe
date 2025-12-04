class Exercise {
  final String name;
  final int score;
  final DateTime submittedAt;

  Exercise(this.name, this.score, this.submittedAt) {}

  bool get isPassed => score >= 60;
}

List<Exercise> passedOnly(List<Exercise> exercises) =>
    exercises.where((e) => e.isPassed).toList();

double averageScore(List<Exercise> exercises) {
  if (exercises.isEmpty) return 0;
  final total = exercises.fold<int>(0, (sum, e) => sum + e.score);
  return total / exercises.length;
}

String? bestStudent(List<Exercise> exercises) {
  if (exercises.isEmpty) return null;
  final best = exercises.reduce((a, b) => a.score >= b.score ? a : b);
  return best.name;
}
