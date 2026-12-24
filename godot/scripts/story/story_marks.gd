class_name StoryMarks
extends RefCounted
## Il segno sopra la testa di un personaggio: [constant NEWS] ha qualcosa per te, [constant REWARD] ti aspetta con la ricompensa,
## [constant EXPECTED] qualcuno ti ha mandato a parlargli.

const NEWS: StringName = &"!"
const REWARD: StringName = &"?"
const EXPECTED: StringName = &"…"
const NONE: StringName = &""


## In ordine di precedenza, come nell'originale. Vale anche per chi dorme.
static func of(journey: Journey, npc_id: String) -> StringName:
	if journey.story.teller() == npc_id:
		return NEWS
	if npc_id == Conversation.KING:
		match journey.story.stage:
			StoryProgress.Stage.BEFORE_OATH:
				return NEWS
			StoryProgress.Stage.ALL_SHARDS, StoryProgress.Stage.KING_FALLEN:
				return REWARD
		return NONE
	var quest: QuestLog.Active = journey.quests.of_giver(npc_id)
	if quest != null and quest.is_ready():
		return REWARD
	if not journey.quests.offer(npc_id, journey.hero.level, journey.story).is_empty():
		return NEWS
	return EXPECTED if journey.quests.is_expected(npc_id) else NONE
