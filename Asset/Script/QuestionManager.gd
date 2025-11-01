extends Node

# Each difficulty tier is an Array of Dictionaries
var pools: Dictionary = {
	"easy": [] as Array[Dictionary],
	"medium": [] as Array[Dictionary],
	"hard": [] as Array[Dictionary],
	"very_hard": [] as Array[Dictionary]
}

func _ready() -> void:
	_load_questions()

func _load_questions() -> void:
	var f := FileAccess.open("res://Data/questions.json", FileAccess.READ)
	if f:
		var text := f.get_as_text()
		f.close()
		var res: Variant = JSON.parse_string(text)
		if typeof(res) == TYPE_DICTIONARY and res.has("questions"):
			for q in res["questions"]:
				var tier := String(q.get("difficulty", "easy"))
				if pools.has(tier):
					pools[tier].append(q)

func get_question(tier: String) -> Dictionary:
	if not pools.has(tier) or pools[tier].is_empty():
		return {"text":"No questions available","choices":["A","B","C","D"],"correct_idx":0,"difficulty":"easy"}
	return pools[tier][randi() % pools[tier].size()]

# Difficulty scaling by height
func tier_for_y(y: float) -> String:
	if y > -300:
		return "easy"
	elif y > -900:
		return "medium"
	elif y > -1600:
		return "hard"
	else:
		return "very_hard"
