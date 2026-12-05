-- FolgaOt: NPC das quests das cidades (data/scripts/helblazer/quests_cidades.lua)
-- O NPC roda em outro ambiente Lua: ele so marca o pedido no storage da quest (parametro quest_storage + 2:
-- 1 = conversa, 2 = recompensa) e o script da quest responde pelo NPC em seguida.
local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid)              npcHandler:onCreatureAppear(cid)            end
function onCreatureDisappear(cid)           npcHandler:onCreatureDisappear(cid)         end
function onCreatureSay(cid, type, msg)      npcHandler:onCreatureSay(cid, type, msg)    end
function onThink()                          npcHandler:onThink()                        end

local BASE = tonumber(NpcSystem.getParameter("quest_storage")) or 0

local function falar(cid, tipo, message)
	if not npcHandler:isFocused(cid) then
		return false
	end
	local player = Player(cid)
	if not player or BASE == 0 then
		return false
	end
	player:setStorageValue(BASE + 2, message:lower():find("recompensa") and 2 or 1)
	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, falar)
npcHandler:addModule(FocusModule:new())
