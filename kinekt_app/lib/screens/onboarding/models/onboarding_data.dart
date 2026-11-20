class OnboardingData {
  int weeklyTrainingDays;
  String firstDayOfWeek;
  String focusArea;
  double weightValue;
  String weightUnit; // 'lbs' or 'kg'
  int heightFt;
  int heightIn;
  int heightCm;
  String heightUnit; // 'ft' or 'cm'
  String activityLevel;
  List<String> bodyConcerns;
  String fitnessLevel;
  String motivation;
  String mainGoal;
  String gender;

  OnboardingData({
    this.weeklyTrainingDays = 4,
    this.firstDayOfWeek = 'SUNDAY',
    this.focusArea = 'Abs',
    this.weightValue = 165.0,
    this.weightUnit = 'lbs',
    this.heightFt = 5,
    this.heightIn = 9,
    this.heightCm = 175,
    this.heightUnit = 'ft',
    this.activityLevel = 'Moderately active',
    List<String>? bodyConcerns,
    this.fitnessLevel = 'Beginner',
    this.motivation = 'Feel confident',
    this.mainGoal = 'Lose Weight',
    this.gender = 'Female',
  }) : bodyConcerns = bodyConcerns ?? ['None'];

  Map<String, dynamic> toJson() => {
        'weeklyTrainingDays': weeklyTrainingDays,
        'firstDayOfWeek': firstDayOfWeek,
        'focusArea': focusArea,
        'weightValue': weightValue,
        'weightUnit': weightUnit,
        'heightFt': heightFt,
        'heightIn': heightIn,
        'heightCm': heightCm,
        'heightUnit': heightUnit,
        'activityLevel': activityLevel,
        'bodyConcerns': bodyConcerns,
        'fitnessLevel': fitnessLevel,
        'motivation': motivation,
        'mainGoal': mainGoal,
        'gender': gender,
      };

  factory OnboardingData.fromJson(Map<String, dynamic> json) => OnboardingData(
        weeklyTrainingDays: json['weeklyTrainingDays'] as int? ?? 4,
        firstDayOfWeek: json['firstDayOfWeek'] as String? ?? 'SUNDAY',
        focusArea: json['focusArea'] as String? ?? 'Abs',
        weightValue: (json['weightValue'] as num?)?.toDouble() ?? 165.0,
        weightUnit: json['weightUnit'] as String? ?? 'lbs',
        heightFt: json['heightFt'] as int? ?? 5,
        heightIn: json['heightIn'] as int? ?? 9,
        heightCm: json['heightCm'] as int? ?? 175,
        heightUnit: json['heightUnit'] as String? ?? 'ft',
        activityLevel: json['activityLevel'] as String? ?? 'Moderately active',
        bodyConcerns: (json['bodyConcerns'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            ['None'],
        fitnessLevel: json['fitnessLevel'] as String? ?? 'Beginner',
        motivation: json['motivation'] as String? ?? 'Feel confident',
        mainGoal: json['mainGoal'] as String? ?? 'Lose Weight',
        gender: json['gender'] as String? ?? 'Female',
      );
}
