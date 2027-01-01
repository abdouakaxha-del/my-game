extends Node

# 4 أجزاء × 30 مرحلة = 120 مرحلة
# كل مرحلة: { "goal_gold": الحد الأدنى من الذهب المطلوب, "env": "بيئة الجزء" }
# حاليًا فارغ، يُملأ في الجلسة الثانية

const PARTS = 4
const STAGES_PER_PART = 30

var stages: Array = []

func _ready() -> void:
    for part in range(PARTS):
        var part_stages = []
        for stage in range(STAGES_PER_PART):
            part_stages.append({
                "goal_gold": (part + 1) * 100 + stage * 20,
                "env": "part_%d" % (part + 1)
            })
        stages.append(part_stages)

func get_stage(part: int, stage: int) -> Dictionary:
    if part < 0 or part >= PARTS:
        return {}
    if stage < 0 or stage >= STAGES_PER_PART:
        return {}
    return stages[part][stage]
