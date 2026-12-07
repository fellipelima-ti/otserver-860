-- FolgaOt - Guia VIP Valentim (barco VIP do porto de Thais): leva quem tem VIP para as cidades VIP
local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)
npcHandler.talkRadius = 5 -- o barco tem 7 sqm de largura: da para falar de qualquer canto

function onCreatureAppear(cid)              npcHandler:onCreatureAppear(cid)            end
function onCreatureDisappear(cid)           npcHandler:onCreatureDisappear(cid)         end
-- depois do "hi" ele escuta tambem o chat normal (nao so o canal NPCs), para ninguem ficar sem resposta
local LOG = true -- TEMPORARIO: mostra no log do servidor o que o Guia ouve (para achar o problema na VPS)
function onCreatureSay(cid, msgtype, msg)
	local id = type(cid) == "userdata" and cid:getId() or cid
	local focado = npcHandler:isFocused(id)
	if LOG then
		local p = Player(id)
		local npc = Npc()
		print(string.format(">> [Guia VIP] ouviu %s: '%s' (tipo %s, focado %s, distancia %s, npc em %s)", p and p:getName() or tostring(id),
			tostring(msg), tostring(msgtype), tostring(focado), p and npc and tostring(npc:getPosition():getDistance(p:getPosition())) or "?",
			npc and string.format("%d,%d,%d", npc:getPosition().x, npc:getPosition().y, npc:getPosition().z) or "?"))
	end
	if focado then
		-- o cliente manda o "hi" de novo ao abrir o canal NPCs: um segundo "hi" cancelava a saudacao que ainda ia sair
		local m = tostring(msg):lower():match("^%s*(.-)%s*$")
		if m == "hi" or m == "hello" or m == "ola" or m == "oi" then
			return
		end
		msgtype = TALKTYPE_PRIVATE_PN
	end
	local ok, erro = pcall(npcHandler.onCreatureSay, npcHandler, cid, msgtype, msg)
	if not ok then
		print(">> [Guia VIP] ERRO: " .. tostring(erro))
	end
end
function onThink()                          npcHandler:onThink()                        end

local escolha = {} -- cid -> cidade VIP escolhida

local function listaCidades()
	local t = {}
	for _, c in ipairs(HELBLAZER_VIP.cidades) do
		if c.ativa then
			t[#t + 1] = "{" .. c.nome .. "}"
		end
	end
	return table.concat(t, ", ")
end

local function pacotesTexto()
	local t = {}
	for _, p in ipairs(HELBLAZER_VIP.pacotes) do
		t[#t + 1] = string.format("%d dias por %d FolgaCoins", p.dias, p.preco)
	end
	return table.concat(t, " ou ")
end

local function explicarVip(cid)
	npcHandler:say(string.format("As cidades VIP (%s) sao so para quem tem VIP. O VIP vale para todos os personagens da conta: " ..
		"+%d%% de experiencia, barco gratis, hunts e bosses VIP, Centro de Treino VIP e uma recompensa por dia (!vip recompensa). " ..
		"Custa %s: diga {!vip comprar 30} ou compre na Store.", listaCidades(), HELBLAZER_VIP.bonusExp, pacotesTexto()), cid)
end

local function creatureSayCallback(cid, type, msg)
	if not npcHandler:isFocused(cid) then
		return false
	end
	local player = Player(cid)
	local m = msg:lower()
	local staff = player:getGroup():getAccess()

	if escolha[cid] and (msgcontains(m, "sim") or msgcontains(m, "yes")) then
		local c = escolha[cid]
		escolha[cid] = nil
		if not helblazerEhVip(player) and not staff then
			explicarVip(cid)
			return true
		end
		if player:isPzLocked() then
			npcHandler:say("Com battle eu nao levo ninguem. Espere passar e volte aqui.", cid)
			return true
		end
		npcHandler:say(string.format("Boa viagem para %s!", c.nome), cid)
		npcHandler:releaseFocus(cid)
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		player:teleportTo(c.chegada)
		c.chegada:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	elseif escolha[cid] and (msgcontains(m, "nao") or msgcontains(m, "no")) then
		escolha[cid] = nil
		npcHandler:say("Tudo bem. Se mudar de ideia, e so dizer: " .. listaCidades() .. ".", cid)
		return true
	end

	if msgcontains(m, "vip") or msgcontains(m, "comprar") or msgcontains(m, "preco") or msgcontains(m, "vantage") then
		if helblazerEhVip(player) then
			npcHandler:say(string.format("Voce tem %d dia(s) de VIP. Para onde quer ir? %s.", helblazerVipDiasRestantes(player), listaCidades()), cid)
		else
			explicarVip(cid)
		end
		return true
	end

	if msgcontains(m, "viajar") or msgcontains(m, "cidades") or msgcontains(m, "destino") or msgcontains(m, "travel") then
		npcHandler:say("Eu levo quem tem VIP para: " .. listaCidades() .. ".", cid)
		return true
	end

	local c = helblazerCidadeVipPorNome(m)
	if c and c.ativa then
		if not helblazerEhVip(player) and not staff then
			npcHandler:say(string.format("%s e uma cidade VIP: so levo quem tem VIP.", c.nome), cid)
			explicarVip(cid)
			return true
		end
		escolha[cid] = c
		npcHandler:say(string.format("Quer ir para {%s}? E de graca para VIP. Diga {sim} ou {nao}.", c.nome), cid)
		return true
	end
	return false
end

local function saudacao(cid)
	local player = Player(cid)
	if LOG then
		print(">> [Guia VIP] respondendo ao hi de " .. (player and player:getName() or tostring(cid)))
	end
	if player and helblazerEhVip(player) then
		npcHandler:setMessage(MESSAGE_GREET, "Ola, |PLAYERNAME|! Sou o Valentim, guia das cidades VIP. Para onde vamos? " .. listaCidades() .. ".")
	else
		npcHandler:setMessage(MESSAGE_GREET, "Ola, |PLAYERNAME|! Sou o Valentim, guia das cidades VIP (" .. listaCidades() ..
			"). So levo quem tem {VIP}. Quer saber como ter?")
	end
	return true
end

npcHandler:setMessage(MESSAGE_FAREWELL, "Ate mais, |PLAYERNAME|!")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Ate mais!")
npcHandler:setCallback(CALLBACK_GREET, saudacao)
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new())
