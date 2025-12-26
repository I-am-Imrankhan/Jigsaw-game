enum PuzzleDifficulty {
  age2to3(2, '2-3 years'),
  age4to5(3, '4-5 years'),
  age6to7(4, '6-7 years'),
  age8Plus(5, '8+ years');

  final int gridSize;
  final String label;

  const PuzzleDifficulty(this.gridSize, this.label);

  static PuzzleDifficulty fromAge(int age) {
    if (age >= 2 && age <= 3) return age2to3;
    if (age >= 4 && age <= 5) return age4to5;
    if (age >= 6 && age <= 7) return age6to7;
    return age8Plus;
  }

  int get totalPieces => gridSize * gridSize;
}



