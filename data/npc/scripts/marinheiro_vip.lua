-- FolgaOt - Marinheiro VIP: copia do Marinheiro Folga que fica no barco VIP do porto de Thais e leva so para as
-- cidades VIP (HELBLAZER_VIP.cidades em data/lib/core/helblazer_vip.lua). So entra no barco quem tem VIP
-- (data/scripts/helblazer/barco_vip.lua); a viagem e de graca.
local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid)              npcHandler:onCreatureAppear(cid)            end
function onCreatureDisappear(cid)           npcHandler:onCreatureDisappear(cid)         end
function onCreatureSay(cid, type, msg)      npcHandler:onCreatureSay(cid, type, msg)    end
function onThink()                          npcHandler:onThink()                        end

local destino = {} -- cid -> cidade VIP escolhida

local function cidadesTexto()
	local t = {}
	for _, c in ipairs(HELBLAZER_VIP.cidades) do
		if c.ativa then
			t[#t + 1] = "{" .. c.nome .. "}"
		end
	end
	return table.concat(t, ", ")
end

local function creatureSayCallback(cid, type, msg)
	if not npcHandler:isFocused(cid) then
		return false
	end
	local player = Player(cid)
	local m = msg:lower()
	local vip = helblazerEhVip(player) or player:getGroup():getAccess()

	if destino[cid] and (msgcontains(m, "sim") or msgcontains(m, "yes")) then
		local c = destino[cid]
		destino[cid] = nil
		if player:isPzLocked() then
			npcHandler:say("Com battle eu nao deixo ninguem subir no barco. Volte mais tarde.", cid)
			return true
		end
		if not vip then
			npcHandler:say(string.format("%s e uma cidade VIP. Compre VIP com FolgaCoins: !vip", c.nome), cid)
			return true
		end
		npcHandler:say(string.format("Boa viagem para %s!", c.nome), cid)
		npcHandler:releaseFocus(cid)
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		player:teleportTo(c.chegada)
		c.chegada:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	elseif destino[cid] and (msgcontains(m, "nao") or msgcontains(m, "no")) then
		destino[cid] = nil
		npcHandler:say("Tudo bem. Para onde entao? " .. cidadesTexto() .. ".", cid)
		return true
	end

	if msgcontains(m, "viajar") or msgcontains(m, "cidades") or msgcontains(m, "destino") or msgcontains(m, "travel") or msgcontains(m, "sail") then
		npcHandler:say("Eu levo quem tem VIP para: " .. cidadesTexto() .. ".", cid)
		return true
	end

	local c = helblazerCidadeVipPorNome(m)
	if c and c.ativa then
		if not vip then
			npcHandler:say(string.format("%s e uma cidade VIP: so levo quem tem VIP. Compre com FolgaCoins: !vip", c.nome), cid)
			return true
		end
		destino[cid] = c
		npcHandler:say(string.format("Quer viajar para {%s} de graca? Diga {sim} ou {nao}.", c.nome), cid)
		return true
	end
	return false
end

npcHandler:setMessage(MESSAGE_GREET, "Ola, |PLAYERNAME|! Sou o Marinheiro VIP. Para qual cidade VIP vamos? " .. cidadesTexto() .. ".")
npcHandler:setMessage(MESSAGE_FAREWELL, "Bons ventos, |PLAYERNAME|!")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Bons ventos!")
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new())
