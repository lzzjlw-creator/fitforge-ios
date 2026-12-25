// 健迹 FitForge iOS — 强类型领域数据模型（支持全量 JSON 序列化离线存储）

enum ExerciseRecordType { weightReps, bodyweightReps, duration, cardio }

class MuscleGroupInfo {
  final String id;
  final String name;
  final String en;
  final String category; // push | pull | legs | core | cardio
  final int targetMin;
  final int targetMax;
  final int recoveryHours;

  const MuscleGroupInfo({
    required this.id,
    required this.name,
    required this.en,
    required this.category,
    required this.targetMin,
    required this.targetMax,
    required this.recoveryHours,
  });
}

class ExerciseDef {
  final String id;
  final String name;
  final String en;
  final String muscle;
  final List<String> secondary;
  final String equipment; // barbell | dumbbell | machine | cable | bodyweight | kettlebell | cardio_eq
  final ExerciseRecordType type;
  final bool isCompound;
  final int defaultRestSec;
  final bool isBig3;
  final String tips;
  final String mistakes;
  final bool isCustom;

  const ExerciseDef({
    required this.id,
    required this.name,
    required this.en,
    required this.muscle,
    this.secondary = const [],
    required this.equipment,
    this.type = ExerciseRecordType.weightReps,
    this.isCompound = true,
    this.defaultRestSec = 90,
    this.isBig3 = false,
    this.tips = '',
    this.mistakes = '',
    this.isCustom = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'en': en,
        'muscle': muscle,
        'secondary': secondary,
        'equipment': equipment,
        'type': type.name,
        'isCompound': isCompound,
        'defaultRestSec': defaultRestSec,
        'isBig3': isBig3,
        'tips': tips,
        'mistakes': mistakes,
        'isCustom': isCustom,
      };

  factory ExerciseDef.fromJson(Map<String, dynamic> j) => ExerciseDef(
        id: j['id'] as String,
        name: j['name'] as String,
        en: (j['en'] as String?) ?? '',
        muscle: (j['muscle'] as String?) ?? 'chest',
        secondary: (j['secondary'] as List?)?.cast<String>() ?? const [],
        equipment: (j['equipment'] as String?) ?? 'barbell',
        type: ExerciseRecordType.values.firstWhere(
          (e) => e.name == j['type'],
          orElse: () => ExerciseRecordType.weightReps,
        ),
        isCompound: (j['isCompound'] as bool?) ?? true,
        defaultRestSec: (j['defaultRestSec'] as int?) ?? 90,
        isBig3: (j['isBig3'] as bool?) ?? false,
        tips: (j['tips'] as String?) ?? '',
        mistakes: (j['mistakes'] as String?) ?? '',
        isCustom: (j['isCustom'] as bool?) ?? true,
      );
}

class WorkoutSet {
  final String id;
  double weightKg;
  int reps;
  int durationSec;
  double distanceKm;
  String setType; // 'N' 正式 | 'W' 热身 | 'D' 递减 | 'F' 力竭 | 'R' 休停
  double rpe;
  bool done;

  WorkoutSet({
    required this.id,
    this.weightKg = 0,
    this.reps = 0,
    this.durationSec = 0,
    this.distanceKm = 0,
    this.setType = 'N',
    this.rpe = 8.0,
    this.done = false,
  });

  WorkoutSet copyWith({
    String? id,
    double? weightKg,
    int? reps,
    int? durationSec,
    double? distanceKm,
    String? setType,
    double? rpe,
    bool? done,
  }) =>
      WorkoutSet(
        id: id ?? this.id,
        weightKg: weightKg ?? this.weightKg,
        reps: reps ?? this.reps,
        durationSec: durationSec ?? this.durationSec,
        distanceKm: distanceKm ?? this.distanceKm,
        setType: setType ?? this.setType,
        rpe: rpe ?? this.rpe,
        done: done ?? this.done,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'weightKg': weightKg,
        'reps': reps,
        'durationSec': durationSec,
        'distanceKm': distanceKm,
        'setType': setType,
        'rpe': rpe,
        'done': done,
      };

  factory WorkoutSet.fromJson(Map<String, dynamic> j) => WorkoutSet(
        id: (j['id'] as String?) ?? 's_${DateTime.now().microsecondsSinceEpoch}',
        weightKg: (j['weightKg'] as num?)?.toDouble() ?? 0,
        reps: (j['reps'] as num?)?.toInt() ?? 0,
        durationSec: (j['durationSec'] as num?)?.toInt() ?? 0,
        distanceKm: (j['distanceKm'] as num?)?.toDouble() ?? 0,
        setType: (j['setType'] as String?) ?? 'N',
        rpe: (j['rpe'] as num?)?.toDouble() ?? 8.0,
        done: (j['done'] as bool?) ?? false,
      );
}

class WorkoutExercise {
  String exerciseId;
  int restSec;
  String? supersetGroup;
  String notes;
  String progressionMode; // 'lp' | 'dp' | 'none'
  double lpIncrement;
  String repRange;
  List<WorkoutSet> sets;

  WorkoutExercise({
    required this.exerciseId,
    this.restSec = 90,
    this.supersetGroup,
    this.notes = '',
    this.progressionMode = 'dp',
    this.lpIncrement = 2.5,
    this.repRange = '8-12',
    required this.sets,
  });

  Map<String, dynamic> toJson() => {
        'exerciseId': exerciseId,
        'restSec': restSec,
        'supersetGroup': supersetGroup,
        'notes': notes,
        'progressionMode': progressionMode,
        'lpIncrement': lpIncrement,
        'repRange': repRange,
        'sets': sets.map((s) => s.toJson()).toList(),
      };

  factory WorkoutExercise.fromJson(Map<String, dynamic> j) => WorkoutExercise(
        exerciseId: j['exerciseId'] as String,
        restSec: (j['restSec'] as num?)?.toInt() ?? 90,
        supersetGroup: j['supersetGroup'] as String?,
        notes: (j['notes'] as String?) ?? '',
        progressionMode: (j['progressionMode'] as String?) ?? 'dp',
        lpIncrement: (j['lpIncrement'] as num?)?.toDouble() ?? 2.5,
        repRange: (j['repRange'] as String?) ?? '8-12',
        sets: ((j['sets'] as List?) ?? [])
            .map((e) => WorkoutSet.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class WorkoutSession {
  final String id;
  String name;
  String? routineId;
  DateTime date;
  int durationSec;
  int activeKcal;
  int effortRating; // 1..10 Apple Fitness 费力程度评分
  String notes;
  String category; // strength | cardio | hiit | core
  List<WorkoutExercise> exercises;

  WorkoutSession({
    required this.id,
    required this.name,
    this.routineId,
    required this.date,
    required this.durationSec,
    this.activeKcal = 0,
    this.effortRating = 7,
    this.notes = '',
    this.category = 'strength',
    required this.exercises,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'routineId': routineId,
        'date': date.toIso8601String(),
        'durationSec': durationSec,
        'activeKcal': activeKcal,
        'effortRating': effortRating,
        'notes': notes,
        'category': category,
        'exercises': exercises.map((e) => e.toJson()).toList(),
      };

  factory WorkoutSession.fromJson(Map<String, dynamic> j) => WorkoutSession(
        id: j['id'] as String,
        name: j['name'] as String,
        routineId: j['routineId'] as String?,
        date: DateTime.parse(j['date'] as String),
        durationSec: (j['durationSec'] as num?)?.toInt() ?? 1800,
        activeKcal: (j['activeKcal'] as num?)?.toInt() ?? 320,
        effortRating: (j['effortRating'] as num?)?.toInt() ?? 7,
        notes: (j['notes'] as String?) ?? '',
        category: (j['category'] as String?) ?? 'strength',
        exercises: ((j['exercises'] as List?) ?? [])
            .map((e) => WorkoutExercise.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class RoutineExerciseItem {
  String exerciseId;
  int targetSets;
  String repRange;
  int restSec;
  String progressionMode; // lp | dp | none
  double lpIncrement;
  String? supersetGroup;

  RoutineExerciseItem({
    required this.exerciseId,
    this.targetSets = 3,
    this.repRange = '8-12',
    this.restSec = 90,
    this.progressionMode = 'dp',
    this.lpIncrement = 2.5,
    this.supersetGroup,
  });

  Map<String, dynamic> toJson() => {
        'exerciseId': exerciseId,
        'targetSets': targetSets,
        'repRange': repRange,
        'restSec': restSec,
        'progressionMode': progressionMode,
        'lpIncrement': lpIncrement,
        'supersetGroup': supersetGroup,
      };

  factory RoutineExerciseItem.fromJson(Map<String, dynamic> j) => RoutineExerciseItem(
        exerciseId: j['exerciseId'] as String,
        targetSets: (j['targetSets'] as num?)?.toInt() ?? 3,
        repRange: (j['repRange'] as String?) ?? '8-12',
        restSec: (j['restSec'] as num?)?.toInt() ?? 90,
        progressionMode: (j['progressionMode'] as String?) ?? 'dp',
        lpIncrement: (j['lpIncrement'] as num?)?.toDouble() ?? 2.5,
        supersetGroup: j['supersetGroup'] as String?,
      );
}

class RoutineTemplate {
  final String id;
  String name;
  String subtitle;
  String program;
  int? weekday; // 1=Mon .. 7=Sun
  String category; // strength | cardio | bodyweight
  int estimatedMin;
  List<RoutineExerciseItem> exercises;

  RoutineTemplate({
    required this.id,
    required this.name,
    this.subtitle = '',
    this.program = '自定义计划',
    this.weekday,
    this.category = 'strength',
    this.estimatedMin = 45,
    required this.exercises,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'subtitle': subtitle,
        'program': program,
        'weekday': weekday,
        'category': category,
        'estimatedMin': estimatedMin,
        'exercises': exercises.map((e) => e.toJson()).toList(),
      };

  factory RoutineTemplate.fromJson(Map<String, dynamic> j) => RoutineTemplate(
        id: j['id'] as String,
        name: j['name'] as String,
        subtitle: (j['subtitle'] as String?) ?? '',
        program: (j['program'] as String?) ?? '自定义计划',
        weekday: (j['weekday'] as num?)?.toInt(),
        category: (j['category'] as String?) ?? 'strength',
        estimatedMin: (j['estimatedMin'] as num?)?.toInt() ?? 45,
        exercises: ((j['exercises'] as List?) ?? [])
            .map((e) => RoutineExerciseItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class BodyWeightEntry {
  final String date; // YYYY-MM-DD
  double weightKg;
  double? bodyFatPct;
  double? muscleKg;

  BodyWeightEntry({
    required this.date,
    required this.weightKg,
    this.bodyFatPct,
    this.muscleKg,
  });

  Map<String, dynamic> toJson() => {
        'date': date,
        'weightKg': weightKg,
        'bodyFatPct': bodyFatPct,
        'muscleKg': muscleKg,
      };

  factory BodyWeightEntry.fromJson(Map<String, dynamic> j) => BodyWeightEntry(
        date: j['date'] as String,
        weightKg: (j['weightKg'] as num).toDouble(),
        bodyFatPct: (j['bodyFatPct'] as num?)?.toDouble(),
        muscleKg: (j['muscleKg'] as num?)?.toDouble(),
      );
}

class BodyMeasurementEntry {
  final String date;
  final Map<String, double> valuesCm; // neck, shoulders, chest, waist, hips, bicepL, bicepR, thighL, thighR, calf

  BodyMeasurementEntry({required this.date, required this.valuesCm});

  Map<String, dynamic> toJson() => {'date': date, 'valuesCm': valuesCm};

  factory BodyMeasurementEntry.fromJson(Map<String, dynamic> j) => BodyMeasurementEntry(
        date: j['date'] as String,
        valuesCm: ((j['valuesCm'] as Map?) ?? {})
            .map((k, v) => MapEntry(k.toString(), (v as num).toDouble())),
      );
}

class FoodCatalogItem {
  final String id;
  final String name;
  final String serving;
  final int kcal;
  final double protein;
  final double carbs;
  final double fat;
  final String category;

  const FoodCatalogItem({
    required this.id,
    required this.name,
    required this.serving,
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.category,
  });
}

class FoodLogEntry {
  final String id;
  final String meal;
  final String name;
  final String serving;
  final int kcal;
  final double protein;
  final double carbs;
  final double fat;

  FoodLogEntry({
    required this.id,
    required this.meal,
    required this.name,
    required this.serving,
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'meal': meal,
        'name': name,
        'serving': serving,
        'kcal': kcal,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
      };

  factory FoodLogEntry.fromJson(Map<String, dynamic> j) => FoodLogEntry(
        id: j['id'] as String,
        meal: j['meal'] as String,
        name: j['name'] as String,
        serving: (j['serving'] as String?) ?? '1份',
        kcal: (j['kcal'] as num).toInt(),
        protein: (j['protein'] as num).toDouble(),
        carbs: (j['carbs'] as num).toDouble(),
        fat: (j['fat'] as num).toDouble(),
      );
}

class DailyActivityLog {
  final String date; // YYYY-MM-DD
  int baseMoveKcal;  // 日常活动消耗（不含体能训练，圆环会叠加当日训练消耗）
  int baseExerciseMin;
  int waterMl;
  int steps;
  double sleepHours;
  int energyRating; // 1..5

  DailyActivityLog({
    required this.date,
    this.baseMoveKcal = 180,
    this.baseExerciseMin = 8,
    this.waterMl = 0,
    this.steps = 5200,
    this.sleepHours = 7.5,
    this.energyRating = 4,
  });

  Map<String, dynamic> toJson() => {
        'date': date,
        'baseMoveKcal': baseMoveKcal,
        'baseExerciseMin': baseExerciseMin,
        'waterMl': waterMl,
        'steps': steps,
        'sleepHours': sleepHours,
        'energyRating': energyRating,
      };

  factory DailyActivityLog.fromJson(Map<String, dynamic> j) => DailyActivityLog(
        date: j['date'] as String,
        baseMoveKcal: (j['baseMoveKcal'] as num?)?.toInt() ?? 180,
        baseExerciseMin: (j['baseExerciseMin'] as num?)?.toInt() ?? 8,
        waterMl: (j['waterMl'] as num?)?.toInt() ?? 0,
        steps: (j['steps'] as num?)?.toInt() ?? 5200,
        sleepHours: (j['sleepHours'] as num?)?.toDouble() ?? 7.5,
        energyRating: (j['energyRating'] as num?)?.toInt() ?? 4,
      );
}

class AppSettings {
  String weightUnit; // 'kg' | 'lb'
  String lengthUnit; // 'cm' | 'in'
  String oneRMFormula; // 'epley' | 'brzycki' | 'lombardi' | 'oconner'
  int moveGoalKcal;
  int exerciseGoalMin;
  int waterGoalMl;
  int weeklyWorkoutGoal;
  double goalWeightKg;
  int kcalTarget;
  int proteinTargetG;
  int carbsTargetG;
  int fatTargetG;
  String scheduleMode; // 'weekly' | 'rotation'
  int rotationIndex;
  String gymProfile; // 'commercial' | 'home_dumbbell' | 'bodyweight_only'
  int defaultRestSec;

  AppSettings({
    this.weightUnit = 'kg',
    this.lengthUnit = 'cm',
    this.oneRMFormula = 'epley',
    this.moveGoalKcal = 600,
    this.exerciseGoalMin = 45,
    this.waterGoalMl = 2500,
    this.weeklyWorkoutGoal = 4,
    this.goalWeightKg = 72.0,
    this.kcalTarget = 2250,
    this.proteinTargetG = 160,
    this.carbsTargetG = 240,
    this.fatTargetG = 65,
    this.scheduleMode = 'weekly',
    this.rotationIndex = 0,
    this.gymProfile = 'commercial',
    this.defaultRestSec = 90,
  });

  Map<String, dynamic> toJson() => {
        'weightUnit': weightUnit,
        'lengthUnit': lengthUnit,
        'oneRMFormula': oneRMFormula,
        'moveGoalKcal': moveGoalKcal,
        'exerciseGoalMin': exerciseGoalMin,
        'waterGoalMl': waterGoalMl,
        'weeklyWorkoutGoal': weeklyWorkoutGoal,
        'goalWeightKg': goalWeightKg,
        'kcalTarget': kcalTarget,
        'proteinTargetG': proteinTargetG,
        'carbsTargetG': carbsTargetG,
        'fatTargetG': fatTargetG,
        'scheduleMode': scheduleMode,
        'rotationIndex': rotationIndex,
        'gymProfile': gymProfile,
        'defaultRestSec': defaultRestSec,
      };

  factory AppSettings.fromJson(Map<String, dynamic> j) => AppSettings(
        weightUnit: (j['weightUnit'] as String?) ?? 'kg',
        lengthUnit: (j['lengthUnit'] as String?) ?? 'cm',
        oneRMFormula: (j['oneRMFormula'] as String?) ?? 'epley',
        moveGoalKcal: (j['moveGoalKcal'] as num?)?.toInt() ?? 600,
        exerciseGoalMin: (j['exerciseGoalMin'] as num?)?.toInt() ?? 45,
        waterGoalMl: (j['waterGoalMl'] as num?)?.toInt() ?? 2500,
        weeklyWorkoutGoal: (j['weeklyWorkoutGoal'] as num?)?.toInt() ?? 4,
        goalWeightKg: (j['goalWeightKg'] as num?)?.toDouble() ?? 72.0,
        kcalTarget: (j['kcalTarget'] as num?)?.toInt() ?? 2250,
        proteinTargetG: (j['proteinTargetG'] as num?)?.toInt() ?? 160,
        carbsTargetG: (j['carbsTargetG'] as num?)?.toInt() ?? 240,
        fatTargetG: (j['fatTargetG'] as num?)?.toInt() ?? 65,
        scheduleMode: (j['scheduleMode'] as String?) ?? 'weekly',
        rotationIndex: (j['rotationIndex'] as num?)?.toInt() ?? 0,
        gymProfile: (j['gymProfile'] as String?) ?? 'commercial',
        defaultRestSec: (j['defaultRestSec'] as num?)?.toInt() ?? 90,
      );
}
