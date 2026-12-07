-- FolgaOt - Marinheiro Folga: viagem para qualquer cidade da lista HELBLAZER_VIAGENS
local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid)              npcHandler:onCreatureAppear(cid)            end
function onCreatureDisappear(cid)           npcHandler:onCreatureDisappear(cid)         end
-- depois do "hi" ele escuta tambem o chat normal (nao so o canal NPCs)
function onCreatureSay(cid, msgtype, msg)
	local id = type(cid) == "userdata" and cid:getId() or cid
	if npcHandler:isFocused(id) then
		-- o cliente manda o "hi" de novo ao abrir o canal NPCs: um segundo "hi" cancelava a saudacao que ainda ia sair
		local m = tostring(msg):lower():match("^%s*(.-)%s*$")
		if m == "hi" or m == "hello" or m == "ola" or m == "oi" then
			return
		end
		msgtype = TALKTYPE_PRIVATE_PN
	end
	npcHandler:onCreatureSay(cid, msgtype, msg)
end
function onThink()                          npcHandler:onThink()                        end

local destino = {} -- cid -> viagem escolhida

local function preco(player)
	if HELBLAZER_VIP.viagemGratis and helblazerEhVip(player) then
		return 0
	end
	return HELBLAZER_VIAGEM_PRECO
end

local function precoTexto(player)
	if preco(player) <= 0 then
		return "de graca"
	end
	return string.format("por %d gold", preco(player))
end

local function aqui(viagem)
	local p = Npc():getPosition()
	local b = viagem.barqueiro
	return p.z == b.z and math.abs(p.x - b.x) <= 30 and math.abs(p.y - b.y) <= 30
end

local function creatureSayCallback(cid, type, msg)
	if not npcHandler:isFocused(cid) then
		return false
	end
	local player = Player(cid)
	local m = msg:lower()

	if destino[cid] and (msgcontains(m, "sim") or msgcontains(m, "yes")) then
		local v = destino[cid]
		destino[cid] = nil
		if player:isPzLocked() then
			npcHandler:say("Com battle eu nao deixo ninguem subir no barco. Volte mais tarde.", cid)
			return true
		end
		if v.vip and not helblazerEhVip(player) then
			npcHandler:say(string.format("%s e uma cidade VIP. Compre VIP com FolgaCoins: !vip", v.nome), cid)
			return true
		end
		if preco(player) > 0 and not player:removeTotalMoney(preco(player)) then
			npcHandler:say(string.format("Voce nao tem %d gold (nem na mochila, nem no banco).", HELBLAZER_VIAGEM_PRECO), cid)
			return true
		end
		npcHandler:say(string.format("Boa viagem para %s!", v.nome), cid)
		npcHandler:releaseFocus(cid)
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		player:teleportTo(v.chegada)
		v.chegada:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	elseif destino[cid] and (msgcontains(m, "nao") or msgcontains(m, "no")) then
		destino[cid] = nil
		npcHandler:say("Tudo bem. Para onde entao? " .. helblazerViagensTexto() .. ".", cid)
		return true
	end

	if msgcontains(m, "viajar") or msgcontains(m, "cidades") or msgcontains(m, "destino") or msgcontains(m, "travel") or msgcontains(m, "sail") then
		npcHandler:say("Eu levo voce para: " .. helblazerViagensTexto() .. ".", cid)
		return true
	end

	local v = helblazerViagemPorNome(m)
	if v then
		if aqui(v) then
			npcHandler:say(string.format("Voce ja esta em %s!", v.nome), cid)
			return true
		end
		if v.vip and not helblazerEhVip(player) then
			npcHandler:say(string.format("%s e uma cidade VIP: so levo quem tem VIP. Compre com FolgaCoins: !vip", v.nome), cid)
			return true
		end
		destino[cid] = v
		npcHandler:say(string.format("Quer viajar para {%s} %s? Diga {sim} ou {nao}.", v.nome, precoTexto(player)), cid)
		return true
	end
	return false
end

npcHandler:setMessage(MESSAGE_GREET, "Ola, |PLAYERNAME|! Sou o Marinheiro Folga. Para onde vamos? " .. helblazerViagensTexto() .. ".")
npcHandler:setMessage(MESSAGE_FAREWELL, "Bons ventos, |PLAYERNAME|!")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Bons ventos!")
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new())
