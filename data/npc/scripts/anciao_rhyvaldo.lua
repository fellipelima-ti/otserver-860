-- FolgaOt: Anciao Rhyvaldo, da quest "A Lenda de Rhyves" (data/scripts/helblazer/lenda_rhyves.lua)
-- O NPC roda em outro ambiente Lua: ele so marca o pedido no storage 47205 (1 = comecar, 2 = recompensa)
-- e o script da quest processa em seguida.
local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid)              npcHandler:onCreatureAppear(cid)            end
function onCreatureDisappear(cid)           npcHandler:onCreatureDisappear(cid)         end
function onCreatureSay(cid, type, msg)      npcHandler:onCreatureSay(cid, type, msg)    end
function onThink()                          npcHandler:onThink()                        end

local ESTADO, PEDIDO = 47200, 47205
local TEXTOS = {
	[1] = "Derrote 200 monstros nas hunts VIP e volte. Diga !lenda para ver quanto falta.",
	[2] = "Procure os 3 braseiros antigos perto dos portais das hunts: na ilha dos elfos, no lago e na caverna dos rotworms.",
	[3] = "Os fragmentos revelaram os guardioes: o Cavaleiro Caido e o Capitao Mare Negra. Derrote os dois.",
	[4] = "Voce conseguiu! Diga {recompensa}.",
	[5] = "Voce ja completou a lenda. Rhyves te agradece.",
}

local function falar(cid, tipo, message)
	if not npcHandler:isFocused(cid) then
		return false
	end
	local player = Player(cid)
	if not player then
		return false
	end
	local msg = message:lower()
	local estado = math.max(0, player:getStorageValue(ESTADO))
	if msg:find("lenda") or msg:find("missao") then
		if estado == 0 then
			player:setStorageValue(PEDIDO, 1)
			npcHandler:say("Dizem que Rhyves foi erguida sobre as ruinas de um reino antigo, protegido por dois guardioes amaldicoados. Primeiro prove o seu valor: derrote 200 monstros nas hunts VIP e volte.", cid)
		else
			npcHandler:say(TEXTOS[estado] or TEXTOS[5], cid)
		end
	elseif msg:find("recompensa") then
		if estado == 4 then
			player:setStorageValue(PEDIDO, 2)
			npcHandler:say("Os guardioes descansam e a lenda vive em voce. Leve isto.", cid)
		else
			npcHandler:say(TEXTOS[estado] or "Pergunte sobre a {lenda}.", cid)
		end
	else
		npcHandler:say("Pergunte sobre a {lenda} ou sobre a {recompensa}.", cid)
	end
	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, falar)
npcHandler:addModule(FocusModule:new())
