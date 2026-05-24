class RecipeMacros {
  const RecipeMacros({
    this.caloriesK,
    this.proteinG,
    this.carbsG,
    this.fatG,
    this.fiberG,
    this.sugarG,
    this.saltMg,
  });
  RecipeMacros scaled(int portions) {
  if (portions <= 1) return this;
  double? s(double? v) => v == null ? null : v * portions;
  return RecipeMacros(
    caloriesK: s(caloriesK),
    proteinG:  s(proteinG),
    carbsG:    s(carbsG),
    fatG:      s(fatG),
    fiberG:    s(fiberG),
    sugarG:    s(sugarG),
    saltMg:    s(saltMg),
  );
}


  final double? caloriesK;
  final double? proteinG;
  final double? carbsG;
  final double? fatG;
  final double? fiberG;
  final double? sugarG;
  final double? saltMg;


  bool get hasData =>
      caloriesK != null ||
      proteinG != null ||
      carbsG != null ||
      fatG != null ||
      fiberG != null ||
      sugarG != null ||
      saltMg != null;



  factory RecipeMacros.fromJson(Map<String, dynamic> json) {
    double? parse(String key) {
      final v = json[key];
      if (v is num) return v.toDouble();
      if (v is String) return double.tryParse(v);
      return null;
    }

    return RecipeMacros(
      caloriesK: parse('caloriesK'),
      proteinG: parse('proteinG'),
      carbsG: parse('carbsG'),
      fatG: parse('fatG'),
      fiberG: parse('fiberG'),
      sugarG: parse('sugarG'),
      saltMg: parse('saltMg'),
    );
    
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        if (caloriesK != null) 'caloriesK': caloriesK,
        if (proteinG != null) 'proteinG': proteinG,
        if (carbsG != null) 'carbsG': carbsG,
        if (fatG != null) 'fatG': fatG,
        if (fiberG != null) 'fiberG': fiberG,
        if (sugarG != null) 'sugarG': sugarG,
        if (saltMg != null) 'saltMg': saltMg,
      };

  @override
  String toString() => 'RecipeMacros('
      'caloriesK: $caloriesK kcal, '
      'protein: ${proteinG}g, '
      'carbs: ${carbsG}g, '
      'fat: ${fatG}g)';
}