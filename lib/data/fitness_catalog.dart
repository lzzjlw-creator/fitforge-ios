import '../models/fitness_models.dart';

/// 健迹 FitForge iOS — 动作百科、经典分化计划、健身食材库、成就奖章与动态 6 周演示数据
class FitnessCatalog {
  static const Map<String, MuscleGroupInfo> muscleGroups = {
    'chest': MuscleGroupInfo(id: 'chest', name: '胸部', en: 'Chest', category: 'push', targetMin: 10, targetMax: 20, recoveryHours: 48),
    'back': MuscleGroupInfo(id: 'back', name: '背部', en: 'Back', category: 'pull', targetMin: 12, targetMax: 22, recoveryHours: 48),
    'traps': MuscleGroupInfo(id: 'traps', name: '斜方上背', en: 'Traps', category: 'pull', targetMin: 6, targetMax: 14, recoveryHours: 36),
    'shoulders': MuscleGroupInfo(id: 'shoulders', name: '肩部', en: 'Shoulders', category: 'push', targetMin: 10, targetMax: 20, recoveryHours: 36),
    'biceps': MuscleGroupInfo(id: 'biceps', name: '肱二头', en: 'Biceps', category: 'pull', targetMin: 8, targetMax: 16, recoveryHours: 36),
    'triceps': MuscleGroupInfo(id: 'triceps', name: '肱三头', en: 'Triceps', category: 'push', targetMin: 8, targetMax: 16, recoveryHours: 36),
    'forearms': MuscleGroupInfo(id: 'forearms', name: '前臂', en: 'Forearms', category: 'pull', targetMin: 4, targetMax: 12, recoveryHours: 24),
    'abs': MuscleGroupInfo(id: 'abs', name: '核心腹肌', en: 'Core', category: 'core', targetMin: 8, targetMax: 16, recoveryHours: 24),
    'lower_back': MuscleGroupInfo(id: 'lower_back', name: '下背', en: 'Lower Back', category: 'pull', targetMin: 4, targetMax: 10, recoveryHours: 60),
    'quads': MuscleGroupInfo(id: 'quads', name: '股四头', en: 'Quads', category: 'legs', targetMin: 10, targetMax: 20, recoveryHours: 60),
    'hamstrings': MuscleGroupInfo(id: 'hamstrings', name: '腘绳肌', en: 'Hamstrings', category: 'legs', targetMin: 8, targetMax: 16, recoveryHours: 60),
    'glutes': MuscleGroupInfo(id: 'glutes', name: '臀部', en: 'Glutes', category: 'legs', targetMin: 8, targetMax: 16, recoveryHours: 48),
    'calves': MuscleGroupInfo(id: 'calves', name: '小腿', en: 'Calves', category: 'legs', targetMin: 8, targetMax: 16, recoveryHours: 36),
    'cardio': MuscleGroupInfo(id: 'cardio', name: '心肺有氧', en: 'Cardio', category: 'cardio', targetMin: 2, targetMax: 7, recoveryHours: 24),
  };

  static const Map<String, String> equipmentNames = {
    'barbell': '杠铃',
    'dumbbell': '哑铃',
    'machine': '固定器械',
    'cable': '绳索',
    'bodyweight': '自重',
    'kettlebell': '壶铃',
    'cardio_eq': '有氧器械',
  };

  static const Map<String, List<String>> gymProfileEquipment = {
    'commercial': ['barbell', 'dumbbell', 'machine', 'cable', 'bodyweight', 'kettlebell', 'cardio_eq'],
    'home_dumbbell': ['dumbbell', 'kettlebell', 'bodyweight'],
    'bodyweight_only': ['bodyweight'],
  };

  static const List<Map<String, String>> measureFields = [
    {'key': 'neck', 'name': '颈围'},
    {'key': 'shoulders', 'name': '肩围'},
    {'key': 'chest', 'name': '胸围'},
    {'key': 'waist', 'name': '腰围'},
    {'key': 'hips', 'name': '臀围'},
    {'key': 'bicepL', 'name': '左上臂'},
    {'key': 'bicepR', 'name': '右上臂'},
    {'key': 'thighL', 'name': '左大腿'},
    {'key': 'thighR', 'name': '右大腿'},
    {'key': 'calf', 'name': '小腿围'},
  ];

  // 64 个精选全覆盖动作百科
  static const List<ExerciseDef> defaultExercises = [
    // 胸部
    ExerciseDef(id: 'bench_press', name: '平板杠铃卧推', en: 'Barbell Bench Press', muscle: 'chest', secondary: ['triceps', 'shoulders'], equipment: 'barbell', defaultRestSec: 150, isBig3: true, tips: '沉肩收紧肩胛骨，脚踩实地面产生脚驱力；轻触胸下部后匀速推起。', mistakes: '避免手肘外展 90° 挤压肩峰。'),
    ExerciseDef(id: 'incline_db_press', name: '上斜哑铃卧推', en: 'Incline Dumbbell Press', muscle: 'chest', secondary: ['shoulders', 'triceps'], equipment: 'dumbbell', defaultRestSec: 120, tips: '椅背调至 30°，重点刺激上胸锁骨部，底端充分拉伸。', mistakes: '凳角超过 45° 易变成肩推。'),
    ExerciseDef(id: 'incline_bb_press', name: '上斜杠铃卧推', en: 'Incline Barbell Press', muscle: 'chest', secondary: ['shoulders', 'triceps'], equipment: 'barbell', defaultRestSec: 120, tips: '落点在锁骨下方上胸处，全程收紧核心。', mistakes: '切忌下放弹胸借力。'),
    ExerciseDef(id: 'db_bench_press', name: '平板哑铃卧推', en: 'Flat Dumbbell Press', muscle: 'chest', secondary: ['triceps', 'shoulders'], equipment: 'dumbbell', defaultRestSec: 120, tips: '自由轨迹深度拉伸胸肌，顶端弧线靠拢。', mistakes: '起杠放杠请借助大腿发力。'),
    ExerciseDef(id: 'cable_fly', name: '龙门架绳索夹胸', en: 'Cable Fly', muscle: 'chest', secondary: ['shoulders'], equipment: 'cable', isCompound: false, defaultRestSec: 75, tips: '微屈肘锁定角度，像环抱大树一样在胸前顶峰停顿 1 秒。', mistakes: '不要做成推胸。'),
    ExerciseDef(id: 'pec_deck', name: '蝴蝶机夹胸', en: 'Pec Deck Fly', muscle: 'chest', secondary: ['shoulders'], equipment: 'machine', isCompound: false, defaultRestSec: 75, tips: '沉肩挺胸，控制 3 秒离心回放。', mistakes: '避免含胸耸肩。'),
    ExerciseDef(id: 'chest_dip', name: '双杠臂屈伸', en: 'Chest Dips', muscle: 'chest', secondary: ['triceps', 'shoulders'], equipment: 'bodyweight', type: ExerciseRecordType.bodyweightReps, defaultRestSec: 120, tips: '躯干微前倾 25°，大臂下放至平行地面后推起。', mistakes: '肩活动度不足时不要下放过深。'),
    ExerciseDef(id: 'push_up', name: '标准俯卧撑', en: 'Push-Up', muscle: 'chest', secondary: ['triceps', 'shoulders', 'abs'], equipment: 'bodyweight', type: ExerciseRecordType.bodyweightReps, defaultRestSec: 60, tips: '头背臀踝成一直线，胸口轻贴地面发力推起。', mistakes: '避免塌腰或撅臀。'),
    ExerciseDef(id: 'machine_chest_press', name: '器械坐姿推胸', en: 'Chest Press Machine', muscle: 'chest', secondary: ['triceps', 'shoulders'], equipment: 'machine', defaultRestSec: 90, tips: '固定轨迹安全力竭，适合找胸肌发力感。', mistakes: '肩胛骨不要离开靠垫。'),

    // 背部
    ExerciseDef(id: 'deadlift', name: '传统杠铃硬拉', en: 'Barbell Deadlift', muscle: 'back', secondary: ['hamstrings', 'glutes', 'lower_back', 'traps', 'forearms'], equipment: 'barbell', defaultRestSec: 180, isBig3: true, tips: '杠铃贴近胫骨中段正上方，拉紧杆消除空隙，瓦氏呼吸锁核心，蹬地伸髋同步站起。', mistakes: '严禁弯腰拱背硬拽。'),
    ExerciseDef(id: 'pull_up', name: '正手引体向上', en: 'Pull-Up', muscle: 'back', secondary: ['biceps', 'forearms', 'traps'], equipment: 'bodyweight', type: ExerciseRecordType.bodyweightReps, defaultRestSec: 120, tips: '启动前先做肩胛下沉，双肘向两侧下方拉动，下巴过杠。', mistakes: '避免甩腿借力或半程不放到底。'),
    ExerciseDef(id: 'chin_up', name: '反手窄距引体', en: 'Chin-Up', muscle: 'back', secondary: ['biceps', 'forearms'], equipment: 'bodyweight', type: ExerciseRecordType.bodyweightReps, defaultRestSec: 120, tips: '掌心朝己与肩同宽，背阔与二头高效协同。', mistakes: '不要圆肩缩脖。'),
    ExerciseDef(id: 'barbell_row', name: '俯身杠铃划船', en: 'Barbell Row', muscle: 'back', secondary: ['traps', 'biceps', 'lower_back'], equipment: 'barbell', defaultRestSec: 120, tips: '俯身约 45° 背部平直，拉向下腹方向，顶端挤压肩胛。', mistakes: '不要大幅甩腰起身。'),
    ExerciseDef(id: 'lat_pulldown', name: '高位下拉', en: 'Lat Pulldown', muscle: 'back', secondary: ['biceps', 'traps'], equipment: 'cable', defaultRestSec: 90, tips: '躯干微倾 15°，沉肩驱动肘部下拉至锁骨处。', mistakes: '避免大幅后仰拉拽。'),
    ExerciseDef(id: 'seated_cable_row', name: '坐姿绳索划船', en: 'Seated Cable Row', muscle: 'back', secondary: ['traps', 'biceps'], equipment: 'cable', defaultRestSec: 90, tips: '挺胸稳住躯干，回放适度拉长背阔，拉回夹紧肩胛。', mistakes: '不要前后大幅晃腰。'),
    ExerciseDef(id: 'single_arm_db_row', name: '单臂哑铃划船', en: 'One-Arm DB Row', muscle: 'back', secondary: ['biceps', 'traps'], equipment: 'dumbbell', defaultRestSec: 75, tips: '沿弧线拉向髋部而非垂直上提，充分刺激背阔肌。', mistakes: '避免躯干过度旋转。'),
    ExerciseDef(id: 't_bar_row', name: 'T杆胸托划船', en: 'T-Bar Row', muscle: 'back', secondary: ['traps', 'biceps'], equipment: 'machine', defaultRestSec: 105, tips: '专注中背厚度，顶峰停顿 1 秒。', mistakes: '胸口不要顶起离垫。'),
    ExerciseDef(id: 'straight_arm_pulldown', name: '直臂绳索下压', en: 'Straight-Arm Pulldown', muscle: 'back', secondary: ['abs'], equipment: 'cable', isCompound: false, defaultRestSec: 60, tips: '双肘微屈锁死，孤立感受背阔肌沿弧线下压收缩。', mistakes: '不要做成三头下压。'),
    ExerciseDef(id: 'face_pull', name: '绳索面拉', en: 'Face Pull', muscle: 'traps', secondary: ['shoulders', 'back'], equipment: 'cable', isCompound: false, defaultRestSec: 60, tips: '拉向眉心并外旋双肩，强化后束与肩袖健康。', mistakes: '重量不宜过大以免后仰。'),
    ExerciseDef(id: 'barbell_shrug', name: '杠铃耸肩', en: 'Barbell Shrug', muscle: 'traps', secondary: ['forearms'], equipment: 'barbell', isCompound: false, defaultRestSec: 60, tips: '垂直向上耸至耳侧停顿 1 秒慢放。', mistakes: '严禁转圈绕肩。'),
    ExerciseDef(id: 'back_extension', name: '罗马椅山羊挺身', en: 'Back Extension', muscle: 'lower_back', secondary: ['glutes', 'hamstrings'], equipment: 'bodyweight', type: ExerciseRecordType.bodyweightReps, isCompound: false, defaultRestSec: 60, tips: '发力伸展至身体平直即可，强化竖脊肌与臀腘。', mistakes: '勿过度反弓腰椎。'),

    // 肩部
    ExerciseDef(id: 'ohp', name: '站姿杠铃推举', en: 'Overhead Press', muscle: 'shoulders', secondary: ['triceps', 'abs', 'traps'], equipment: 'barbell', defaultRestSec: 135, tips: '臀腹收紧锁骨盆，杠铃从锁骨垂直推起过顶锁定。', mistakes: '避免严重塌腰。'),
    ExerciseDef(id: 'seated_db_press', name: '坐姿哑铃推举', en: 'Seated DB Press', muscle: 'shoulders', secondary: ['triceps'], equipment: 'dumbbell', defaultRestSec: 105, tips: '靠背 75°–80°，肘部略前收呈肩胛骨平面保护肩关节。', mistakes: '双肘勿完全向正两侧外翻。'),
    ExerciseDef(id: 'lateral_raise', name: '哑铃侧平举', en: 'Lateral Raise', muscle: 'shoulders', secondary: ['traps'], equipment: 'dumbbell', isCompound: false, defaultRestSec: 60, tips: '微俯身，肘引领向斜前 30° 举至肩高，不耸肩。', mistakes: '忌用大重量大幅甩动。'),
    ExerciseDef(id: 'cable_lateral_raise', name: '单臂绳索侧平举', en: 'Cable Lateral Raise', muscle: 'shoulders', secondary: ['traps'], equipment: 'cable', isCompound: false, defaultRestSec: 60, tips: '底端持续张力，增宽肩部中束神器。', mistakes: '保持躯干稳定不侧倾。'),
    ExerciseDef(id: 'rear_delt_fly', name: '蝴蝶机反向飞鸟', en: 'Reverse Pec Deck', muscle: 'shoulders', secondary: ['traps', 'back'], equipment: 'machine', isCompound: false, defaultRestSec: 60, tips: '胸贴靠垫，双臂向两侧远端打开孤立后束。', mistakes: '勿拼命夹肩胛让斜方代偿。'),
    ExerciseDef(id: 'arnold_press', name: '阿诺德推举', en: 'Arnold Press', muscle: 'shoulders', secondary: ['triceps'], equipment: 'dumbbell', defaultRestSec: 90, tips: '推起过程顺滑旋腕，兼顾前束与中束。', mistakes: '动作连贯不卡顿。'),
    ExerciseDef(id: 'pike_pushup', name: '折刀俯卧撑', en: 'Pike Push-Up', muscle: 'shoulders', secondary: ['triceps', 'chest'], equipment: 'bodyweight', type: ExerciseRecordType.bodyweightReps, defaultRestSec: 75, tips: '倒 V 支撑，头顶向前下方点地模拟推举。', mistakes: '手肘向斜后方屈曲。'),

    // 手臂
    ExerciseDef(id: 'barbell_curl', name: '站姿杠铃弯举', en: 'Barbell Curl', muscle: 'biceps', secondary: ['forearms'], equipment: 'barbell', isCompound: false, defaultRestSec: 75, tips: '大臂贴紧体侧，顶峰挤压 1 秒，3 秒慢放。', mistakes: '避免后仰借力。'),
    ExerciseDef(id: 'ez_bar_curl', name: '曲杆弯举', en: 'EZ-Bar Curl', muscle: 'biceps', secondary: ['forearms'], equipment: 'barbell', isCompound: false, defaultRestSec: 75, tips: '自然握角解放手腕压力，便于上重量渐进。', mistakes: '底端保持轻微张力。'),
    ExerciseDef(id: 'incline_db_curl', name: '上斜哑铃弯举', en: 'Incline DB Curl', muscle: 'biceps', secondary: ['forearms'], equipment: 'dumbbell', isCompound: false, defaultRestSec: 75, tips: '45° 椅背拉伸位深度刺激二头长头。', mistakes: '发力时手肘不要大幅前摆。'),
    ExerciseDef(id: 'hammer_curl', name: '哑铃锤式弯举', en: 'Hammer Curl', muscle: 'biceps', secondary: ['forearms'], equipment: 'dumbbell', isCompound: false, defaultRestSec: 60, tips: '对握强化肱肌与前臂，提升手臂视觉厚度。', mistakes: '手腕中立不勾腕。'),
    ExerciseDef(id: 'preacher_curl', name: '牧师凳弯举', en: 'Preacher Curl', muscle: 'biceps', secondary: ['forearms'], equipment: 'machine', isCompound: false, defaultRestSec: 75, tips: '杜绝借力精准孤立二头肌。', mistakes: '底端切勿猛然锁死肘关节。'),
    ExerciseDef(id: 'tricep_pushdown', name: '绳索三头下压', en: 'Tricep Pushdown', muscle: 'triceps', secondary: [], equipment: 'cable', isCompound: false, defaultRestSec: 60, tips: '大臂固定贴身，底端向两侧撕开绳索顶峰收缩。', mistakes: '勿用体重压绳索。'),
    ExerciseDef(id: 'overhead_tricep_ext', name: '过顶绳索臂屈伸', en: 'Overhead Tricep Ext', muscle: 'triceps', secondary: [], equipment: 'cable', isCompound: false, defaultRestSec: 75, tips: '手臂高举充分拉长并轰炸三头长头。', mistakes: '核心绷紧不塌腰。'),
    ExerciseDef(id: 'skull_crusher', name: '仰卧曲杆臂屈伸', en: 'Skull Crusher', muscle: 'triceps', secondary: [], equipment: 'barbell', isCompound: false, defaultRestSec: 90, tips: '大臂微向头顶倾斜 15° 保持全程张力。', mistakes: '肘部不适可换哑铃对握。'),
    ExerciseDef(id: 'diamond_pushup', name: '钻石俯卧撑', en: 'Diamond Push-Up', muscle: 'triceps', secondary: ['chest'], equipment: 'bodyweight', type: ExerciseRecordType.bodyweightReps, defaultRestSec: 60, tips: '双手呈菱形，高效孤立三头肌。', mistakes: '勿塌腰。'),
    ExerciseDef(id: 'farmers_walk', name: '重物农夫行走', en: 'Farmers Walk', muscle: 'forearms', secondary: ['traps', 'abs'], equipment: 'dumbbell', type: ExerciseRecordType.duration, defaultRestSec: 90, tips: '沉肩收腹匀速行走，全面提升握力与核心稳定。', mistakes: '避免耸肩摇晃。'),

    // 下肢
    ExerciseDef(id: 'squat', name: '杠铃颈后深蹲', en: 'Barbell Back Squat', muscle: 'quads', secondary: ['glutes', 'hamstrings', 'lower_back', 'abs'], equipment: 'barbell', defaultRestSec: 180, isBig3: true, tips: '瓦氏呼吸绷紧腹压，屈髋屈膝同步蹲至大腿平行或低于水平，膝盖对准脚尖方向蹬起。', mistakes: '避免膝内扣与脚跟离地。'),
    ExerciseDef(id: 'front_squat', name: '杠铃颈前深蹲', en: 'Front Squat', muscle: 'quads', secondary: ['abs', 'glutes', 'traps'], equipment: 'barbell', defaultRestSec: 150, tips: '肘高抬稳架锁骨前，躯干更直立，极大强化股四与上背。', mistakes: '避免肘塌陷导致滑杠。'),
    ExerciseDef(id: 'leg_press', name: '倒蹬机腿举', en: '45° Leg Press', muscle: 'quads', secondary: ['glutes', 'hamstrings'], equipment: 'machine', defaultRestSec: 120, tips: '下背紧贴靠垫不卷起，安全上大重量。', mistakes: '顶端严禁完全锁死膝关节！'),
    ExerciseDef(id: 'hack_squat', name: '哈克深蹲', en: 'Hack Squat', muscle: 'quads', secondary: ['glutes'], equipment: 'machine', defaultRestSec: 120, tips: '背贴滑板深蹲折叠，极佳的股四增肌动作。', mistakes: '脚跟全程贴板。'),
    ExerciseDef(id: 'bulgarian_split_squat', name: '保加利亚分腿蹲', en: 'Bulgarian Split Squat', muscle: 'quads', secondary: ['glutes', 'hamstrings'], equipment: 'dumbbell', defaultRestSec: 90, tips: '单腿稳定与臀腿塑形王牌，躯干直立偏股四、微前倾偏臀。', mistakes: '前膝不要内扣。'),
    ExerciseDef(id: 'goblet_squat', name: '高脚杯深蹲', en: 'Goblet Squat', muscle: 'quads', secondary: ['glutes', 'abs'], equipment: 'dumbbell', defaultRestSec: 90, tips: '胸前捧哑铃，最适合建立标准深蹲模式与居家练腿。', mistakes: '避免驼背。'),
    ExerciseDef(id: 'leg_extension', name: '坐姿腿屈伸', en: 'Leg Extension', muscle: 'quads', secondary: [], equipment: 'machine', isCompound: false, defaultRestSec: 60, tips: '顶峰停顿 1 秒挤出股四分离度，慢速离心。', mistakes: '不要惯性踢腿。'),
    ExerciseDef(id: 'rdl', name: '罗马尼亚硬拉 (RDL)', en: 'Romanian Deadlift', muscle: 'hamstrings', secondary: ['glutes', 'lower_back', 'forearms'], equipment: 'barbell', defaultRestSec: 120, tips: '微屈膝锁角度，屈髋臀部后推，杠铃贴腿下放至腘绳肌强烈拉紧后夹臀站起。', mistakes: '切忌弯腰凑低度。'),
    ExerciseDef(id: 'db_rdl', name: '哑铃罗马尼亚硬拉', en: 'Dumbbell RDL', muscle: 'hamstrings', secondary: ['glutes', 'lower_back'], equipment: 'dumbbell', defaultRestSec: 90, tips: '居家与健身房通用练后链神技。', mistakes: '脊柱中立不圆背。'),
    ExerciseDef(id: 'seated_leg_curl', name: '坐姿腿弯举', en: 'Seated Leg Curl', muscle: 'hamstrings', secondary: [], equipment: 'machine', isCompound: false, defaultRestSec: 75, tips: '屈髋位拉伸腘绳肌，增肌效率极佳。', mistakes: '压垫务必压紧大腿。'),
    ExerciseDef(id: 'lying_leg_curl', name: '俯卧腿弯举', en: 'Lying Leg Curl', muscle: 'hamstrings', secondary: ['calves'], equipment: 'machine', isCompound: false, defaultRestSec: 75, tips: '髋部紧贴卧垫不抬起，顶峰充分收缩。', mistakes: '避免撅臀借力。'),
    ExerciseDef(id: 'hip_thrust', name: '杠铃臀推', en: 'Barbell Hip Thrust', muscle: 'glutes', secondary: ['hamstrings', 'quads'], equipment: 'barbell', defaultRestSec: 105, tips: '收下巴沉肋骨，顶起至水平且小腿垂直地面，顶峰夹臀 1–2 秒。', mistakes: '勿仰头超伸腰椎。'),
    ExerciseDef(id: 'kettlebell_swing', name: '壶铃摇摆', en: 'Kettlebell Swing', muscle: 'glutes', secondary: ['hamstrings', 'lower_back', 'cardio'], equipment: 'kettlebell', defaultRestSec: 75, tips: '爆发力伸髋弹起壶铃，手臂保持放松。', mistakes: '勿做成深蹲硬抬。'),
    ExerciseDef(id: 'standing_calf_raise', name: '站姿提踵', en: 'Standing Calf Raise', muscle: 'calves', secondary: [], equipment: 'machine', isCompound: false, defaultRestSec: 60, tips: '底端停顿 1–2 秒消除弹震，顶端全力踮高挤压。', mistakes: '切忌快速上下弹动。'),

    // 核心
    ExerciseDef(id: 'plank', name: '标准平板支撑', en: 'Plank', muscle: 'abs', secondary: ['shoulders', 'glutes'], equipment: 'bodyweight', type: ExerciseRecordType.duration, isCompound: false, defaultRestSec: 60, tips: '骨盆微后倾夹紧臀腹，肘向脚拉制造全身张力。', mistakes: '勿塌腰或翘臀过高。'),
    ExerciseDef(id: 'hanging_leg_raise', name: '悬垂举腿', en: 'Hanging Leg Raise', muscle: 'abs', secondary: ['forearms'], equipment: 'bodyweight', type: ExerciseRecordType.bodyweightReps, defaultRestSec: 75, tips: '核心在于卷动骨盆让尾椎上卷，而非单纯摆腿。', mistakes: '避免身体大幅晃荡。'),
    ExerciseDef(id: 'cable_crunch', name: '跪姿绳索卷腹', en: 'Cable Crunch', muscle: 'abs', secondary: [], equipment: 'cable', isCompound: false, defaultRestSec: 60, tips: '固定髋部，纯靠胸椎卷曲将肋骨拉向骨盆，可量化负重。', mistakes: '勿屁股后坐借力。'),
    ExerciseDef(id: 'ab_wheel', name: '健腹轮滚动', en: 'Ab Wheel Rollout', muscle: 'abs', secondary: ['back', 'shoulders'], equipment: 'bodyweight', type: ExerciseRecordType.bodyweightReps, defaultRestSec: 75, tips: '全程微拱背锁紧骨盆后倾，推出至可控距离拉回。', mistakes: '感觉得塌腰立即缩行程。'),
    ExerciseDef(id: 'side_plank', name: '侧桥平板支撑', en: 'Side Plank', muscle: 'abs', secondary: ['shoulders'], equipment: 'bodyweight', type: ExerciseRecordType.duration, isCompound: false, defaultRestSec: 45, tips: '强效训练腹斜肌与脊柱抗侧屈稳定。', mistakes: '勿让骨盆下坠。'),

    // 有氧
    ExerciseDef(id: 'running', name: '户外跑 / 跑步机', en: 'Running', muscle: 'cardio', secondary: ['quads', 'calves'], equipment: 'cardio_eq', type: ExerciseRecordType.cardio, defaultRestSec: 60, tips: 'Zone 2 低心率稳态跑高效燃脂且对力量恢复负担小。', mistakes: '勿步幅过大重脚跟着地。'),
    ExerciseDef(id: 'incline_walk', name: '坡度快走 (12-3-30)', en: 'Incline Walk', muscle: 'cardio', secondary: ['glutes', 'calves'], equipment: 'cardio_eq', type: ExerciseRecordType.cardio, defaultRestSec: 60, tips: '坡度 10%–12%、速度 5km/h，护膝高效不掉肌。', mistakes: '尽量不双手死抓扶手后挂。'),
    ExerciseDef(id: 'cycling', name: '室内单车 / 功率车', en: 'Indoor Cycling', muscle: 'cardio', secondary: ['quads', 'calves'], equipment: 'cardio_eq', type: ExerciseRecordType.cardio, defaultRestSec: 60, tips: '最低点膝微屈 15°，低冲击燃脂与恢复利器。', mistakes: '座高过低易伤膝。'),
    ExerciseDef(id: 'rowing_machine', name: '划船机有氧', en: 'Rowing Machine', muscle: 'cardio', secondary: ['back', 'quads', 'abs'], equipment: 'cardio_eq', type: ExerciseRecordType.cardio, defaultRestSec: 60, tips: '发力顺序：蹬腿→后倾→拉桨；回桨反向。', mistakes: '勿先弯臂再蹬腿。'),
    ExerciseDef(id: 'jump_rope', name: '跳绳燃脂', en: 'Jump Rope', muscle: 'cardio', secondary: ['calves', 'shoulders'], equipment: 'bodyweight', type: ExerciseRecordType.duration, defaultRestSec: 60, tips: '前脚掌轻盈点地，手腕小幅摇绳。', mistakes: '勿跳得过高全脚掌落地。'),
  ];

  // 6 套经典苹果卡片风格训练计划
  static List<RoutineTemplate> defaultRoutines() => [
        RoutineTemplate(
          id: 'ppl_push',
          name: 'PPL 推日 · 胸肩三头',
          subtitle: '平板卧推线性递增 + 上胸与肩中束雕刻',
          program: 'PPL 推拉腿',
          weekday: 1,
          category: 'strength',
          estimatedMin: 55,
          exercises: [
            RoutineExerciseItem(exerciseId: 'bench_press', targetSets: 4, repRange: '5-8', restSec: 150, progressionMode: 'lp', lpIncrement: 2.5),
            RoutineExerciseItem(exerciseId: 'incline_db_press', targetSets: 3, repRange: '8-12', restSec: 120, progressionMode: 'dp', lpIncrement: 2.0),
            RoutineExerciseItem(exerciseId: 'ohp', targetSets: 3, repRange: '6-10', restSec: 120, progressionMode: 'lp', lpIncrement: 2.5),
            RoutineExerciseItem(exerciseId: 'cable_fly', targetSets: 3, repRange: '12-15', restSec: 75, progressionMode: 'dp', supersetGroup: 'A'),
            RoutineExerciseItem(exerciseId: 'lateral_raise', targetSets: 4, repRange: '12-15', restSec: 60, progressionMode: 'dp', lpIncrement: 1.0, supersetGroup: 'A'),
            RoutineExerciseItem(exerciseId: 'tricep_pushdown', targetSets: 3, repRange: '10-15', restSec: 60, progressionMode: 'dp'),
          ],
        ),
        RoutineTemplate(
          id: 'ppl_pull',
          name: 'PPL 拉日 · 背阔二头',
          subtitle: '硬拉力量主导 + 垂直水平拉均衡发展',
          program: 'PPL 推拉腿',
          weekday: 3,
          category: 'strength',
          estimatedMin: 55,
          exercises: [
            RoutineExerciseItem(exerciseId: 'deadlift', targetSets: 3, repRange: '5-5', restSec: 180, progressionMode: 'lp', lpIncrement: 5.0),
            RoutineExerciseItem(exerciseId: 'pull_up', targetSets: 4, repRange: '6-10', restSec: 120, progressionMode: 'dp'),
            RoutineExerciseItem(exerciseId: 'barbell_row', targetSets: 4, repRange: '6-10', restSec: 120, progressionMode: 'lp', lpIncrement: 2.5),
            RoutineExerciseItem(exerciseId: 'face_pull', targetSets: 3, repRange: '15-20', restSec: 60, progressionMode: 'dp', supersetGroup: 'A'),
            RoutineExerciseItem(exerciseId: 'ez_bar_curl', targetSets: 3, repRange: '8-12', restSec: 75, progressionMode: 'dp', supersetGroup: 'A'),
          ],
        ),
        RoutineTemplate(
          id: 'ppl_legs',
          name: 'PPL 腿日 · 臀腿核心',
          subtitle: '深蹲 + 罗马尼亚硬拉前后链黄金组合',
          program: 'PPL 推拉腿',
          weekday: 5,
          category: 'strength',
          estimatedMin: 60,
          exercises: [
            RoutineExerciseItem(exerciseId: 'squat', targetSets: 4, repRange: '5-8', restSec: 180, progressionMode: 'lp', lpIncrement: 2.5),
            RoutineExerciseItem(exerciseId: 'rdl', targetSets: 3, repRange: '8-10', restSec: 120, progressionMode: 'lp', lpIncrement: 2.5),
            RoutineExerciseItem(exerciseId: 'leg_press', targetSets: 3, repRange: '10-12', restSec: 120, progressionMode: 'dp', lpIncrement: 5.0),
            RoutineExerciseItem(exerciseId: 'seated_leg_curl', targetSets: 3, repRange: '10-15', restSec: 75, progressionMode: 'dp'),
            RoutineExerciseItem(exerciseId: 'standing_calf_raise', targetSets: 4, repRange: '12-15', restSec: 60, progressionMode: 'dp'),
            RoutineExerciseItem(exerciseId: 'cable_crunch', targetSets: 3, repRange: '12-15', restSec: 60, progressionMode: 'dp'),
          ],
        ),
        RoutineTemplate(
          id: 'sl5x5_a',
          name: 'StrongLifts 5×5 · 力量日',
          subtitle: '经典三大项线性冲刺，达标自动加重',
          program: 'StrongLifts 5×5',
          weekday: 6,
          category: 'strength',
          estimatedMin: 50,
          exercises: [
            RoutineExerciseItem(exerciseId: 'squat', targetSets: 5, repRange: '5-5', restSec: 180, progressionMode: 'lp', lpIncrement: 2.5),
            RoutineExerciseItem(exerciseId: 'bench_press', targetSets: 5, repRange: '5-5', restSec: 150, progressionMode: 'lp', lpIncrement: 2.5),
            RoutineExerciseItem(exerciseId: 'barbell_row', targetSets: 5, repRange: '5-5', restSec: 150, progressionMode: 'lp', lpIncrement: 2.5),
          ],
        ),
        RoutineTemplate(
          id: 'home_fullbody',
          name: '居家哑铃全身塑形',
          subtitle: '无需固定器械，40分钟全身高效代谢',
          program: '居家塑形',
          weekday: 7,
          category: 'bodyweight',
          estimatedMin: 40,
          exercises: [
            RoutineExerciseItem(exerciseId: 'goblet_squat', targetSets: 4, repRange: '10-15', restSec: 75, progressionMode: 'dp', lpIncrement: 2.0),
            RoutineExerciseItem(exerciseId: 'push_up', targetSets: 4, repRange: '12-20', restSec: 60, progressionMode: 'dp'),
            RoutineExerciseItem(exerciseId: 'single_arm_db_row', targetSets: 3, repRange: '10-12', restSec: 75, progressionMode: 'dp', lpIncrement: 2.0),
            RoutineExerciseItem(exerciseId: 'db_rdl', targetSets: 3, repRange: '10-12', restSec: 75, progressionMode: 'dp', lpIncrement: 2.0),
            RoutineExerciseItem(exerciseId: 'plank', targetSets: 3, repRange: '60s', restSec: 45, progressionMode: 'none'),
          ],
        ),
        RoutineTemplate(
          id: 'zone2_cardio',
          name: 'Zone 2 燃脂有氧 + 核心',
          subtitle: '低心率高效燃脂，促进血液循环恢复',
          program: '心肺恢复',
          weekday: 2,
          category: 'cardio',
          estimatedMin: 35,
          exercises: [
            RoutineExerciseItem(exerciseId: 'running', targetSets: 1, repRange: '5km', restSec: 60, progressionMode: 'none'),
            RoutineExerciseItem(exerciseId: 'plank', targetSets: 3, repRange: '60s', restSec: 45, progressionMode: 'none'),
          ],
        ),
      ];

  static const List<FoodCatalogItem> foodCatalog = [
    FoodCatalogItem(id: 'chicken', name: '香煎/水煮鸡胸肉', serving: '100g', kcal: 133, protein: 24.6, carbs: 1.2, fat: 3.0, category: '蛋白质'),
    FoodCatalogItem(id: 'beef', name: '瘦牛腱 / 菲力牛排', serving: '100g', kcal: 158, protein: 26.0, carbs: 0, fat: 5.5, category: '蛋白质'),
    FoodCatalogItem(id: 'egg', name: '全鸡蛋 (大)', serving: '1个', kcal: 86, protein: 7.5, carbs: 0.7, fat: 5.8, category: '蛋白质'),
    FoodCatalogItem(id: 'salmon', name: '挪威三文鱼排', serving: '100g', kcal: 208, protein: 20.4, carbs: 0, fat: 13.4, category: '蛋白质'),
    FoodCatalogItem(id: 'shrimp', name: '鲜虾仁', serving: '100g', kcal: 85, protein: 18.6, carbs: 0.8, fat: 0.8, category: '蛋白质'),
    FoodCatalogItem(id: 'whey', name: '乳清蛋白粉', serving: '1勺(30g)', kcal: 120, protein: 24.0, carbs: 3.0, fat: 1.5, category: '补剂'),
    FoodCatalogItem(id: 'yogurt', name: '无糖希腊酸奶', serving: '150g', kcal: 95, protein: 15.0, carbs: 5.5, fat: 1.0, category: '乳制品'),
    FoodCatalogItem(id: 'milk', name: '低脂纯牛奶', serving: '250ml', kcal: 110, protein: 8.5, carbs: 12.0, fat: 3.0, category: '乳制品'),
    FoodCatalogItem(id: 'tofu', name: '北豆腐', serving: '100g', kcal: 98, protein: 10.2, carbs: 2.0, fat: 5.2, category: '蛋白质'),
    FoodCatalogItem(id: 'rice', name: '白米饭 (熟)', serving: '150g', kcal: 174, protein: 3.9, carbs: 38.8, fat: 0.4, category: '碳水'),
    FoodCatalogItem(id: 'oats', name: '传统燕麦片 (干)', serving: '50g', kcal: 189, protein: 6.8, carbs: 33.0, fat: 3.4, category: '碳水'),
    FoodCatalogItem(id: 'sweet_potato', name: '蒸红薯', serving: '150g', kcal: 135, protein: 2.4, carbs: 31.2, fat: 0.2, category: '碳水'),
    FoodCatalogItem(id: 'bread', name: '全麦吐司', serving: '2片', kcal: 196, protein: 8.0, carbs: 34.0, fat: 2.8, category: '碳水'),
    FoodCatalogItem(id: 'banana', name: '香蕉', serving: '1根', kcal: 105, protein: 1.3, carbs: 27.0, fat: 0.4, category: '水果'),
    FoodCatalogItem(id: 'apple', name: '苹果', serving: '1个', kcal: 95, protein: 0.5, carbs: 25.0, fat: 0.3, category: '水果'),
    FoodCatalogItem(id: 'broccoli', name: '西兰花', serving: '150g', kcal: 51, protein: 4.2, carbs: 9.8, fat: 0.5, category: '蔬果'),
    FoodCatalogItem(id: 'avocado', name: '牛油果', serving: '半个', kcal: 120, protein: 1.5, carbs: 6.4, fat: 11.0, category: '优质脂肪'),
    FoodCatalogItem(id: 'almonds', name: '原味巴旦木', serving: '25g', kcal: 145, protein: 5.3, carbs: 5.4, fat: 12.5, category: '优质脂肪'),
    FoodCatalogItem(id: 'coffee', name: '美式黑咖啡', serving: '1杯', kcal: 5, protein: 0.3, carbs: 0, fat: 0, category: '饮品'),
  ];

  static String dateKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// 生成动态 6 周贴近真实的演示数据（含每日三环记录、19 场渐进训练、体测与今日饮食）
  static Map<String, dynamic> generateSeedBundle() {
    final now = DateTime.now();
    DateTime ago(int days, [int hour = 18, int min = 30]) {
      final d = now.subtract(Duration(days: days));
      return DateTime(d.year, d.month, d.day, hour, min);
    }

    int sid = 1;
    WorkoutSet mk(double w, int r, {String t = 'N', double rpe = 8.0}) =>
        WorkoutSet(id: 'seed_${sid++}', weightKg: w, reps: r, setType: t, rpe: rpe, done: true);

    final planOffsets = [
      (41, 'push', 0), (39, 'pull', 0), (37, 'legs', 0),
      (34, 'push', 1), (32, 'pull', 1), (30, 'legs', 1),
      (27, 'push', 2), (25, 'pull', 2), (22, 'legs', 2), (20, 'cardio', 0),
      (18, 'push', 3), (16, 'pull', 3), (13, 'legs', 3),
      (11, 'push', 4), (9, 'pull', 4), (6, 'legs', 4),
      (4, 'push', 5), (2, 'pull', 5), (1, 'cardio', 1),
    ];

    final workouts = <WorkoutSession>[];
    for (int i = 0; i < planOffsets.length; i++) {
      final (dAgo, kind, step) = planOffsets[i];
      if (kind == 'push') {
        final bp = 70.0 + step * 2.5;
        final inc = 24.0 + (step ~/ 2) * 2.0;
        final ohp = 42.5 + (step ~/ 2) * 2.5;
        workouts.add(WorkoutSession(
          id: 'w_seed_$i',
          name: 'PPL 推日 · 胸肩三头',
          routineId: 'ppl_push',
          date: ago(dAgo, 19, 10),
          durationSec: 3360 + (i % 3) * 240,
          activeKcal: 390 + step * 12,
          effortRating: 7 + (step % 2),
          category: 'strength',
          notes: step == 5 ? '卧推状态极佳，最后一组稳稳推起！' : '控制离心节奏，稳定渐进。',
          exercises: [
            WorkoutExercise(exerciseId: 'bench_press', restSec: 150, progressionMode: 'lp', sets: [
              mk(40, 10, t: 'W', rpe: 5), mk(60, 5, t: 'W', rpe: 6),
              mk(bp, 6, rpe: 7.5), mk(bp, 6, rpe: 8.0), mk(bp, 6, rpe: 8.5), mk(bp, 5 + (step % 2), rpe: 9.0),
            ]),
            WorkoutExercise(exerciseId: 'incline_db_press', restSec: 120, sets: [mk(inc, 10), mk(inc, 10, rpe: 8.5), mk(inc, 9, rpe: 9)]),
            WorkoutExercise(exerciseId: 'ohp', restSec: 120, sets: [mk(ohp, 8), mk(ohp, 8, rpe: 8.5), mk(ohp, 7, rpe: 9)]),
            WorkoutExercise(exerciseId: 'cable_fly', restSec: 75, supersetGroup: 'A', sets: [mk(15, 14), mk(15, 13, rpe: 8.5), mk(15, 12, t: 'D', rpe: 9.5)]),
            WorkoutExercise(exerciseId: 'lateral_raise', restSec: 60, supersetGroup: 'A', sets: [mk(10, 15), mk(10, 15, rpe: 8.5), mk(10, 14, rpe: 9), mk(10, 13, t: 'F', rpe: 10)]),
            WorkoutExercise(exerciseId: 'tricep_pushdown', restSec: 60, sets: [mk(25 + (step ~/ 2) * 2.5, 12), mk(25 + (step ~/ 2) * 2.5, 12), mk(25 + (step ~/ 2) * 2.5, 11, rpe: 9)]),
          ],
        ));
      } else if (kind == 'pull') {
        final dl = 115.0 + step * 5.0;
        final row = 60.0 + step * 2.5;
        final curl = 27.5 + (step ~/ 2) * 2.5;
        workouts.add(WorkoutSession(
          id: 'w_seed_$i',
          name: 'PPL 拉日 · 背阔二头',
          routineId: 'ppl_pull',
          date: ago(dAgo, 18, 45),
          durationSec: 3480 + (i % 3) * 180,
          activeKcal: 420 + step * 14,
          effortRating: 8,
          category: 'strength',
          notes: step == 5 ? '硬拉破个人新纪录，背部泵感拉满！' : '沉肩启动，专注背阔发力。',
          exercises: [
            WorkoutExercise(exerciseId: 'deadlift', restSec: 180, progressionMode: 'lp', sets: [
              mk(70, 6, t: 'W', rpe: 5), mk(dl, 5, rpe: 8), mk(dl, 5, rpe: 8.5), mk(dl, 5, rpe: 9),
            ]),
            WorkoutExercise(exerciseId: 'pull_up', restSec: 120, sets: [mk(0, 8 + (step ~/ 2)), mk(0, 8, rpe: 8.5), mk(0, 7, rpe: 9)]),
            WorkoutExercise(exerciseId: 'barbell_row', restSec: 120, progressionMode: 'lp', sets: [mk(row, 8), mk(row, 8, rpe: 8.5), mk(row, 8, rpe: 9)]),
            WorkoutExercise(exerciseId: 'face_pull', restSec: 60, supersetGroup: 'A', sets: [mk(17.5, 16, rpe: 7.5), mk(17.5, 16), mk(17.5, 15, rpe: 8.5)]),
            WorkoutExercise(exerciseId: 'ez_bar_curl', restSec: 75, supersetGroup: 'A', sets: [mk(curl, 10), mk(curl, 10, rpe: 8.5), mk(curl, 9, rpe: 9)]),
          ],
        ));
      } else if (kind == 'legs') {
        final sq = 95.0 + step * 5.0;
        final rdl = 75.0 + step * 2.5;
        final lp = 160.0 + step * 10.0;
        workouts.add(WorkoutSession(
          id: 'w_seed_$i',
          name: 'PPL 腿日 · 臀腿核心',
          routineId: 'ppl_legs',
          date: ago(dAgo, 19, 15),
          durationSec: 3840 + (i % 3) * 180,
          activeKcal: 480 + step * 15,
          effortRating: 9,
          category: 'strength',
          notes: '深蹲全程稳定蹲到底，臀腿燃爆！',
          exercises: [
            WorkoutExercise(exerciseId: 'squat', restSec: 180, progressionMode: 'lp', sets: [
              mk(60, 8, t: 'W', rpe: 5), mk(80, 4, t: 'W', rpe: 6),
              mk(sq, 6, rpe: 8), mk(sq, 6, rpe: 8.5), mk(sq, 6, rpe: 9), mk(sq, 5, rpe: 9),
            ]),
            WorkoutExercise(exerciseId: 'rdl', restSec: 120, progressionMode: 'lp', sets: [mk(rdl, 10), mk(rdl, 10, rpe: 8.5), mk(rdl, 9, rpe: 9)]),
            WorkoutExercise(exerciseId: 'leg_press', restSec: 120, sets: [mk(lp, 12), mk(lp, 12, rpe: 8.5), mk(lp, 11, rpe: 9)]),
            WorkoutExercise(exerciseId: 'seated_leg_curl', restSec: 75, sets: [mk(45, 12), mk(45, 12, rpe: 8.5), mk(45, 11, rpe: 9)]),
            WorkoutExercise(exerciseId: 'standing_calf_raise', restSec: 60, sets: [mk(55, 15), mk(55, 15), mk(55, 14, rpe: 9)]),
            WorkoutExercise(exerciseId: 'cable_crunch', restSec: 60, sets: [mk(35, 15), mk(35, 15), mk(35, 14, rpe: 9)]),
          ],
        ));
      } else {
        workouts.add(WorkoutSession(
          id: 'w_seed_$i',
          name: 'Zone 2 燃脂有氧 + 核心',
          routineId: 'zone2_cardio',
          date: ago(dAgo, 8, 15),
          durationSec: 2100,
          activeKcal: 340 + step * 25,
          effortRating: 5,
          category: 'cardio',
          notes: '稳态心率 138 bpm，轻松微汗恢复极佳。',
          exercises: [
            WorkoutExercise(exerciseId: 'running', restSec: 60, sets: [
              WorkoutSet(id: 'sc_$i', distanceKm: 5.0 + step * 0.5, durationSec: 1680 + step * 120, setType: 'N', rpe: 7, done: true),
            ]),
            WorkoutExercise(exerciseId: 'plank', restSec: 45, sets: [
              WorkoutSet(id: 'sp1_$i', durationSec: 60, setType: 'N', rpe: 7.5, done: true),
              WorkoutSet(id: 'sp2_$i', durationSec: 60, setType: 'N', rpe: 8.0, done: true),
              WorkoutSet(id: 'sp3_$i', durationSec: 65, setType: 'N', rpe: 8.5, done: true),
            ]),
          ],
        ));
      }
    }

    final weights = [
      BodyWeightEntry(date: dateKey(ago(40)), weightKg: 76.4, bodyFatPct: 18.6, muscleKg: 35.1),
      BodyWeightEntry(date: dateKey(ago(35)), weightKg: 76.0, bodyFatPct: 18.3, muscleKg: 35.2),
      BodyWeightEntry(date: dateKey(ago(30)), weightKg: 75.7, bodyFatPct: 18.1, muscleKg: 35.2),
      BodyWeightEntry(date: dateKey(ago(25)), weightKg: 75.3, bodyFatPct: 17.8, muscleKg: 35.3),
      BodyWeightEntry(date: dateKey(ago(20)), weightKg: 75.0, bodyFatPct: 17.4, muscleKg: 35.4),
      BodyWeightEntry(date: dateKey(ago(15)), weightKg: 74.7, bodyFatPct: 17.1, muscleKg: 35.5),
      BodyWeightEntry(date: dateKey(ago(10)), weightKg: 74.4, bodyFatPct: 16.8, muscleKg: 35.6),
      BodyWeightEntry(date: dateKey(ago(6)), weightKg: 74.2, bodyFatPct: 16.6, muscleKg: 35.7),
      BodyWeightEntry(date: dateKey(ago(3)), weightKg: 74.0, bodyFatPct: 16.4, muscleKg: 35.8),
      BodyWeightEntry(date: dateKey(ago(0)), weightKg: 73.8, bodyFatPct: 16.2, muscleKg: 35.9),
    ];

    final measures = [
      BodyMeasurementEntry(date: dateKey(ago(38)), valuesCm: {'neck': 38.2, 'shoulders': 118.0, 'chest': 99.0, 'waist': 83.5, 'hips': 96.5, 'bicepL': 35.8, 'bicepR': 36.1, 'thighL': 56.5, 'thighR': 56.8, 'calf': 37.2}),
      BodyMeasurementEntry(date: dateKey(ago(18)), valuesCm: {'neck': 38.1, 'shoulders': 118.8, 'chest': 100.2, 'waist': 81.2, 'hips': 96.0, 'bicepL': 36.2, 'bicepR': 36.5, 'thighL': 57.0, 'thighR': 57.3, 'calf': 37.4}),
      BodyMeasurementEntry(date: dateKey(ago(0)), valuesCm: {'neck': 38.0, 'shoulders': 119.5, 'chest': 101.0, 'waist': 79.4, 'hips': 95.8, 'bicepL': 36.6, 'bicepR': 36.9, 'thighL': 57.4, 'thighR': 57.7, 'calf': 37.6}),
    ];

    final todayK = dateKey(now);
    final nutrition = <String, List<FoodLogEntry>>{
      todayK: [
        FoodLogEntry(id: 'fn1', meal: '早餐', name: '传统燕麦片 (干)', serving: '50g', kcal: 189, protein: 6.8, carbs: 33.0, fat: 3.4),
        FoodLogEntry(id: 'fn2', meal: '早餐', name: '全鸡蛋 (大)', serving: '2个', kcal: 172, protein: 15.0, carbs: 1.4, fat: 11.6),
        FoodLogEntry(id: 'fn3', meal: '早餐', name: '低脂纯牛奶', serving: '250ml', kcal: 110, protein: 8.5, carbs: 12.0, fat: 3.0),
        FoodLogEntry(id: 'fn4', meal: '午餐', name: '香煎/水煮鸡胸肉', serving: '200g', kcal: 266, protein: 49.2, carbs: 2.4, fat: 6.0),
        FoodLogEntry(id: 'fn5', meal: '午餐', name: '白米饭 (熟)', serving: '225g', kcal: 261, protein: 5.9, carbs: 58.2, fat: 0.6),
        FoodLogEntry(id: 'fn6', meal: '午餐', name: '西兰花', serving: '150g', kcal: 51, protein: 4.2, carbs: 9.8, fat: 0.5),
        FoodLogEntry(id: 'fn7', meal: '加餐', name: '乳清蛋白粉', serving: '1勺(30g)', kcal: 120, protein: 24.0, carbs: 3.0, fat: 1.5),
        FoodLogEntry(id: 'fn8', meal: '加餐', name: '香蕉', serving: '1根', kcal: 105, protein: 1.3, carbs: 27.0, fat: 0.4),
      ],
    };

    // 过去 28 天的三环基础日常活动记录
    final dailyLogs = <String, DailyActivityLog>{};
    for (int d = 0; d < 28; d++) {
      final k = dateKey(ago(d));
      dailyLogs[k] = DailyActivityLog(
        date: k,
        baseMoveKcal: d == 0 ? 430 : 210 + (d % 4) * 45,
        baseExerciseMin: d == 0 ? 32 : 12 + (d % 3) * 8,
        waterMl: d == 0 ? 1750 : 2000 + (d % 3) * 250,
        steps: d == 0 ? 8420 : 6800 + (d % 5) * 950,
        sleepHours: 7.2 + (d % 3) * 0.4,
        energyRating: 4,
      );
    }

    return {
      'workouts': workouts,
      'weights': weights,
      'measures': measures,
      'nutrition': nutrition,
      'dailyLogs': dailyLogs,
    };
  }
}
