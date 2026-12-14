extends Node
class_name WildrootQuestManager
signal quest_started(quest_id: StringName)
signal quest_progress_changed(quest_id: StringName, progress: int, target: int)
signal quest_completed(quest_id: StringName)
const QUESTS := {
    &"gather_wood": {"title": "Gather Wood", "description": "Collect 5 pieces of wood.", "target": 5, "reward_xp": 25},
    &"collect_stone": {"title": "Collect Stone", "description": "Collect 3 stones.", "target": 3, "reward_xp": 20}
}
var active_quests: Dictionary = {}
var completed_quests: Array[StringName] = []
func start_quest(quest_id: StringName) -> bool:
    if not QUESTS.has(quest_id) or active_quests.has(quest_id) or completed_quests.has(quest_id):
        return false
    active_quests[quest_id] = 0
    quest_started.emit(quest_id)
    quest_progress_changed.emit(quest_id, 0, int(QUESTS[quest_id]["target"]))
    return true
func add_progress(quest_id: StringName, amount: int = 1) -> bool:
    if amount <= 0 or not active_quests.has(quest_id):
        return false
    var target := int(QUESTS[quest_id]["target"])
    var progress := mini(int(active_quests[quest_id]) + amount, target)
    active_quests[quest_id] = progress
    quest_progress_changed.emit(quest_id, progress, target)
    if progress >= target:
        active_quests.erase(quest_id)
        completed_quests.append(quest_id)
        quest_completed.emit(quest_id)
    return true
func get_quest_data(quest_id: StringName) -> Dictionary:
    if not QUESTS.has(quest_id):
        return {}
    var result: Dictionary = QUESTS[quest_id].duplicate(true)
    result["progress"] = int(active_quests.get(quest_id, 0))
    result["active"] = active_quests.has(quest_id)
    result["completed"] = completed_quests.has(quest_id)
    return result
