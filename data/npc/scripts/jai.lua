-- FolgaOt - Jai da Boavista: guardiao dos 12 portais das hunts da Folgaria
local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid)              npcHandler:onCreatureAppear(cid)            end
function onCreatureDisappear(cid)           npcHandler:onCreatureDisappear(cid)         end
function onCreatureSay(cid, type, msg)      npcHandler:onCreatureSay(cid, type, msg)    end
function onThink()                          npcHandler:onThink()                        end

local function creatureSayCallback(cid, type, msg)
	if not npcHandler:isFocused(cid) then
		return false
	end
	local m = msg:lower()
	if msgcontains(m, "hunt") or msgcontains(m, "portais") or msgcontains(m, "portal") or msgcontains(m, "caverna") then
		npcHandler:say("Os portais ficam espalhados pela Folgaria, um em cada canto, com dois braseiros do lado. " .. folgariaHuntsTexto(), cid)
		return true
	elseif msgcontains(m, "nome") or msgcontains(m, "quem") then
		npcHandler:say("Sou Jai da Boavista. Ja cacei em todo canto deste mundo, e agora conto aos aventureiros onde ficam as hunts da Folgaria.", cid)
		return true
	elseif msgcontains(m, "ajuda") or msgcontains(m, "help") then
		npcHandler:say("Pise num portal para entrar na hunt. Se ela ainda nao estiver aberta, o portal te devolve. Diga {hunts} para ver a lista.", cid)
		return true
	end
	return false
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new())
