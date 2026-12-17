import 'tables.dart';

typedef SeedExercise = (String, MuscleGroup, Equipment, TrackingType);

const _wr = TrackingType.weightReps;
const _r = TrackingType.reps;
const _t = TrackingType.time;

const _m = Equipment.machine;
const _d = Equipment.dumbbell;
const _b = Equipment.barbell;
const _bw = Equipment.bodyweight;

const seedExercises = <SeedExercise>[
  ('Тяга верхнего блока', MuscleGroup.back, _m, _wr),
  ('Тяга горизонтального блока', MuscleGroup.back, _m, _wr),
  ('Рычажная тяга (Хаммер)', MuscleGroup.back, _m, _wr),
  ('Тяга гантели в наклоне', MuscleGroup.back, _d, _wr),
  ('Шраги с гантелями', MuscleGroup.back, _d, _wr),
  ('Пуловер с гантелью', MuscleGroup.back, _d, _wr),
  ('Тяга штанги в наклоне', MuscleGroup.back, _b, _wr),
  ('Становая тяга', MuscleGroup.back, _b, _wr),
  ('Подтягивания', MuscleGroup.back, _bw, _r),
  ('Гиперэкстензия', MuscleGroup.back, _bw, _r),
  ('Австралийские подтягивания', MuscleGroup.back, _bw, _r),

  ('Жим в тренажёре сидя', MuscleGroup.chest, _m, _wr),
  ('Бабочка (пек-дек)', MuscleGroup.chest, _m, _wr),
  ('Кроссовер', MuscleGroup.chest, _m, _wr),
  ('Жим гантелей лёжа', MuscleGroup.chest, _d, _wr),
  ('Жим гантелей на наклонной', MuscleGroup.chest, _d, _wr),
  ('Разводка гантелей', MuscleGroup.chest, _d, _wr),
  ('Жим штанги лёжа', MuscleGroup.chest, _b, _wr),
  ('Жим штанги на наклонной', MuscleGroup.chest, _b, _wr),
  ('Отжимания', MuscleGroup.chest, _bw, _r),
  ('Отжимания на брусьях', MuscleGroup.chest, _bw, _r),

  ('Жим ногами', MuscleGroup.legs, _m, _wr),
  ('Разгибание ног', MuscleGroup.legs, _m, _wr),
  ('Сгибание ног лёжа', MuscleGroup.legs, _m, _wr),
  ('Гакк-присед', MuscleGroup.legs, _m, _wr),
  ('Ягодичный мост в тренажёре', MuscleGroup.legs, _m, _wr),
  ('Выпады с гантелями', MuscleGroup.legs, _d, _wr),
  ('Румынская тяга с гантелями', MuscleGroup.legs, _d, _wr),
  ('Гоблет-присед', MuscleGroup.legs, _d, _wr),
  ('Присед со штангой', MuscleGroup.legs, _b, _wr),
  ('Ягодичный мост со штангой', MuscleGroup.legs, _b, _wr),
  ('Приседания', MuscleGroup.legs, _bw, _r),
  ('Болгарские выпады', MuscleGroup.legs, _bw, _r),
  ('Подъём на носки', MuscleGroup.legs, _bw, _r),

  ('Разгибание рук на блоке', MuscleGroup.arms, _m, _wr),
  ('Сгибание рук на блоке', MuscleGroup.arms, _m, _wr),
  ('Скамья Скотта в тренажёре', MuscleGroup.arms, _m, _wr),
  ('Сгибание рук с гантелями', MuscleGroup.arms, _d, _wr),
  ('Молотки', MuscleGroup.arms, _d, _wr),
  ('Французский жим с гантелью', MuscleGroup.arms, _d, _wr),
  ('Подъём штанги на бицепс', MuscleGroup.arms, _b, _wr),
  ('Обратные отжимания от скамьи', MuscleGroup.arms, _bw, _r),
  ('Узкие отжимания', MuscleGroup.arms, _bw, _r),

  ('Жим в тренажёре на плечи', MuscleGroup.shoulders, _m, _wr),
  ('Обратная бабочка', MuscleGroup.shoulders, _m, _wr),
  ('Жим гантелей сидя', MuscleGroup.shoulders, _d, _wr),
  ('Махи гантелями в стороны', MuscleGroup.shoulders, _d, _wr),
  ('Подъём рук перед собой на блоке', MuscleGroup.shoulders, _m, _wr),
  ('Подъём гантелей перед собой', MuscleGroup.shoulders, _d, _wr),
  ('Махи гантелями в наклоне', MuscleGroup.shoulders, _d, _wr),
  ('Армейский жим', MuscleGroup.shoulders, _b, _wr),
  ('Тяга штанги к подбородку', MuscleGroup.shoulders, _b, _wr),
  ('Подъём штанги перед собой', MuscleGroup.shoulders, _b, _wr),

  ('Скручивания в тренажёре', MuscleGroup.abs, _m, _wr),
  ('Скручивания', MuscleGroup.abs, _bw, _r),
  ('Подъём ног в висе', MuscleGroup.abs, _bw, _r),
  ('Планка', MuscleGroup.abs, _bw, _t),
];
