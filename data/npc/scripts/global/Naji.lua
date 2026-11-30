local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)
 
local Topic, count, transfer = {}, {}, {}
 
function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end
function onThink() npcHandler:onThink() end
 
local function getCount(s)
	local b, e = s:find('%d+')
	return b and e and math.min(4294967295, tonumber(s:sub(b, e))) or -1
end
 
local function findPlayer(name)
	local q = db.getResult('SELECT name FROM players WHERE name=' .. db.escapeString(name) .. ' LIMIT 1'), nil
	if q:getID() == -1 then
		return
	end
	local r = q:getDataString('name')
	q:free()
	return r
end
 
function greet(cid)
	Topic[cid], count[cid], transfer[cid] = nil, nil, nil
	return true
end
 
function creatureSayCallback(cid, type, msg)
	if not npcHandler:isFocused(cid) then
		return false
	elseif (msgcontains(msg, 'balance') or msgcontains(msg, 'saldo')) then
		npcHandler:say('O saldo da sua conta e de ' .. getPlayerBalance(cid) .. ' gold.', cid)
		Topic[cid] = nil
	elseif (msgcontains(msg, 'deposit') or msgcontains(msg, 'depositar')) and msgcontains(msg, 'all') then
		if getPlayerMoney(cid) == 0 then
			npcHandler:say('Voce nao tem ouro com voce.', cid)
			Topic[cid] = nil
		else
			count[cid] = getPlayerMoney(cid)
			npcHandler:say('Quer mesmo depositar ' .. count[cid] .. ' gold?', cid)
			Topic[cid] = 2
		end
	elseif (msgcontains(msg, 'deposit') or msgcontains(msg, 'depositar')) then
		if getCount(msg) == 0 then
			npcHandler:say('Voce esta brincando, ne??', cid)
			Topic[cid] = nil
		elseif getCount(msg) ~= -1 then
			if getPlayerMoney(cid) >= getCount(msg) then
				count[cid] = getCount(msg)
				npcHandler:say('Quer mesmo depositar ' .. count[cid] .. ' gold?', cid)
				Topic[cid] = 2
			else
				npcHandler:say('Voce nao tem ouro suficiente.', cid)
				Topic[cid] = nil
			end
		elseif getPlayerMoney(cid) == 0 then
			npcHandler:say('Voce nao tem ouro com voce.', cid)
			Topic[cid] = nil
		else
			npcHandler:say('Quanto ouro voce quer depositar?', cid)
			Topic[cid] = 1
		end
	elseif Topic[cid] == 1 then
		if getCount(msg) == -1 then
			npcHandler:say('Quanto ouro voce quer depositar?', cid)
			Topic[cid] = 1
		elseif getPlayerMoney(cid) >= getCount(msg) then
			count[cid] = getCount(msg)
			npcHandler:say('Quer mesmo depositar ' .. count[cid] .. ' gold?', cid)
			Topic[cid] = 2
		else
			npcHandler:say('Voce nao tem ouro suficiente.', cid)
			Topic[cid] = nil
		end
	elseif (msgcontains(msg, 'yes') or msgcontains(msg, 'sim')) and Topic[cid] == 2 then
		if doPlayerRemoveMoney(cid, count[cid]) then
			doPlayerSetBalance(cid, getPlayerBalance(cid) + count[cid])
			npcHandler:say('Pronto! Depositamos ' .. count[cid] .. ' gold na sua conta. Pode sacar quando quiser.', cid)
		else
			npcHandler:say('Que pena, parece que voce perdeu o ouro. Espero que encontre!', cid)
		end
		Topic[cid] = nil
	elseif (msgcontains(msg, 'no') or msgcontains(msg, 'nao')) and Topic[cid] == 2 then
		npcHandler:say('Como quiser. Posso ajudar em mais alguma coisa?', cid)
		Topic[cid] = nil
	elseif (msgcontains(msg, 'withdraw') or msgcontains(msg, 'sacar')) then
		if getCount(msg) == 0 then
			npcHandler:say('Claro: quem nao pede nada, nao ganha nada!', cid)
			Topic[cid] = nil
		elseif getCount(msg) ~= -1 then
			if getPlayerBalance(cid) >= getCount(msg) then
				count[cid] = getCount(msg)
				npcHandler:say('Tem certeza que quer sacar ' .. count[cid] .. ' gold da sua conta?', cid)
				Topic[cid] = 4
			else
				npcHandler:say('Nao ha ouro suficiente na sua conta.', cid)
				Topic[cid] = nil
			end
		elseif getPlayerBalance(cid) == 0 then
			npcHandler:say('Voce nao tem dinheiro no banco.', cid)
			Topic[cid] = nil
		else
			npcHandler:say('Quanto ouro voce quer sacar?', cid)
			Topic[cid] = 3
		end
	elseif Topic[cid] == 3 then
		if getCount(msg) == -1 then
			npcHandler:say('Quanto ouro voce quer sacar?', cid)
			Topic[cid] = 3
		elseif getPlayerBalance(cid) >= getCount(msg) then
			count[cid] = getCount(msg)
			npcHandler:say('Tem certeza que quer sacar ' .. count[cid] .. ' gold da sua conta?', cid)
			Topic[cid] = 4
		else
			npcHandler:say('Nao ha ouro suficiente na sua conta.', cid)
			Topic[cid] = nil
		end
	elseif (msgcontains(msg, 'yes') or msgcontains(msg, 'sim')) and Topic[cid] == 4 then
		if getPlayerBalance(cid) >= count[cid] then
			doPlayerAddMoney(cid, count[cid])
			doPlayerSetBalance(cid, getPlayerBalance(cid) - count[cid])
			npcHandler:say('Aqui esta, ' .. count[cid] .. ' gold. Precisa de mais alguma coisa?', cid)
		else
			npcHandler:say('Nao ha ouro suficiente na sua conta.', cid)
		end
		Topic[cid] = nil
	elseif (msgcontains(msg, 'no') or msgcontains(msg, 'nao')) and Topic[cid] == 4 then
		npcHandler:say('O cliente manda! Volte quando quiser sacar seu dinheiro.', cid)
		Topic[cid] = nil
	elseif (msgcontains(msg, 'transfer') or msgcontains(msg, 'transferir')) then
		if getCount(msg) == 0 then
			npcHandler:say('Pense com calma, ta bom?', cid)
			Topic[cid] = nil
		elseif getCount(msg) ~= -1 then
			count[cid] = getCount(msg)
			if getPlayerBalance(cid) >= count[cid] then
				npcHandler:say('Para quem voce quer transferir ' .. count[cid] .. ' gold?', cid)
				Topic[cid] = 6
			else
				npcHandler:say('Nao ha ouro suficiente na sua conta.', cid)
				Topic[cid] = nil
			end
		else
			npcHandler:say('Quanto ouro voce quer transferir?', cid)
			Topic[cid] = 5
		end
	elseif Topic[cid] == 5 then
		if getCount(msg) == -1 then
			npcHandler:say('Quanto ouro voce quer transferir?', cid)
			Topic[cid] = 5
		else
			count[cid] = getCount(msg)
			if getPlayerBalance(cid) >= count[cid] then
				npcHandler:say('Para quem voce quer transferir ' .. count[cid] .. ' gold?', cid)
				Topic[cid] = 6
			else
				npcHandler:say('Nao ha ouro suficiente na sua conta.', cid)
				Topic[cid] = nil
			end
		end
	elseif Topic[cid] == 6 then
		local v = getPlayerByName(msg)
		if getPlayerBalance(cid) >= count[cid] then
			if v then
				transfer[cid] = msg
				npcHandler:say('Quer mesmo transferir ' .. count[cid] .. ' gold para ' .. getPlayerName(v) .. '?', cid)
				Topic[cid] = 7
			elseif findPlayer(msg):lower() == msg:lower() then
				transfer[cid] = msg
				npcHandler:say('Quer mesmo transferir ' .. count[cid] .. ' gold para ' .. findPlayer(msg) .. '?', cid)
				Topic[cid] = 7
			else
				npcHandler:say('Esse jogador nao existe.', cid)
				Topic[cid] = nil
			end
		else
			npcHandler:say('Nao ha ouro suficiente na sua conta.', cid)
			Topic[cid] = nil
		end
	elseif Topic[cid] == 7 and (msgcontains(msg, 'yes') or msgcontains(msg, 'sim')) then
		if getPlayerBalance(cid) >= count[cid] then
			local v = getPlayerByName(transfer[cid])
			if v then
				doPlayerSetBalance(cid, getPlayerBalance(cid) - count[cid])
				doPlayerSetBalance(v, getPlayerBalance(v) + count[cid])
				npcHandler:say('Muito bem. Voce transferiu ' .. count[cid] .. ' gold para ' .. getPlayerName(v) .. '.', cid)
			elseif findPlayer(transfer[cid]):lower() == transfer[cid]:lower() then
				doPlayerSetBalance(cid, getPlayerBalance(cid) - count[cid])
				db.executeQuery('UPDATE players SET balance=balance+' .. count[cid] .. ' WHERE name=' .. db.escapeString(transfer[cid]) .. ' LIMIT 1')
				npcHandler:say('Muito bem. Voce transferiu ' .. count[cid] .. ' gold para ' .. findPlayer(transfer[cid]) .. '.', cid)
			else
				npcHandler:say('Esse jogador nao existe.', cid)
			end
		else
			npcHandler:say('Nao ha ouro suficiente na sua conta.', cid)
		end
		Topic[cid] = nil
	elseif Topic[cid] == 7 and (msgcontains(msg, 'no') or msgcontains(msg, 'nao')) then
		npcHandler:say('Certo, posso ajudar em mais alguma coisa?', cid)
		Topic[cid] = nil
	elseif msgcontains(msg, 'change gold') then
		npcHandler:say('Quantas platinum coins voce quer?', cid)
		Topic[cid] = 8
	elseif Topic[cid] == 8 then
		if getCount(msg) < 1 then
			npcHandler:say('Hum, posso ajudar em outra coisa?', cid)
			Topic[cid] = nil
		else
			count[cid] = math.min(500, getCount(msg))
			npcHandler:say('Entao voce quer trocar ' .. count[cid] * 100 .. ' gold coins por ' .. count[cid] .. ' platinum coins?', cid)
			Topic[cid] = 9
		end
	elseif Topic[cid] == 9 then
		if (msgcontains(msg, 'yes') or msgcontains(msg, 'sim')) then
			if doPlayerRemoveItem(cid, 2148, count[cid] * 100) then
				npcHandler:say('Aqui esta.', cid)
				doPlayerAddItem(cid, 2152, count[cid])
			else
				npcHandler:say('Desculpe, voce nao tem gold coins suficientes.', cid)
			end
		else
			npcHandler:say('Bem, posso ajudar em mais alguma coisa?', cid)
		end
		Topic[cid] = nil
	elseif msgcontains(msg, 'change platinum') then
		npcHandler:say('Quer trocar suas platinum coins por {gold} ou {crystal}?', cid)
		Topic[cid] = 10
	elseif Topic[cid] == 10 then
		if msgcontains(msg, 'gold') then
			npcHandler:say('Quantas platinum coins voce quer trocar por gold?', cid)
			Topic[cid] = 11
		elseif msgcontains(msg, 'crystal') then
			npcHandler:say('Quantas crystal coins voce quer?', cid)
			Topic[cid] = 13
		else
			npcHandler:say('Bem, posso ajudar em mais alguma coisa?', cid)
			Topic[cid] = nil
		end
	elseif Topic[cid] == 11 then
		if getCount(msg) < 1 then
			npcHandler:say('Hum, posso ajudar em outra coisa?', cid)
			Topic[cid] = nil
		else
			count[cid] = math.min(500, getCount(msg))
			npcHandler:say('Entao voce quer trocar ' .. count[cid] .. ' platinum coins por ' .. count[cid] * 100 .. ' gold coins?', cid)
			Topic[cid] = 12
		end
	elseif Topic[cid] == 12 then
		if (msgcontains(msg, 'yes') or msgcontains(msg, 'sim')) then
			if doPlayerRemoveItem(cid, 2152, count[cid]) then
				npcHandler:say('Aqui esta.', cid)
				doPlayerAddItem(cid, 2148, count[cid] * 100)
			else
				npcHandler:say('Desculpe, voce nao tem platinum coins suficientes.', cid)
			end
		else
			npcHandler:say('Bem, posso ajudar em mais alguma coisa?', cid)
		end
		Topic[cid] = nil
	elseif Topic[cid] == 13 then
		if getCount(msg) < 1 then
			npcHandler:say('Hum, posso ajudar em outra coisa?', cid)
			Topic[cid] = nil
		else
			count[cid] = math.min(500, getCount(msg))
			npcHandler:say('Entao voce quer trocar ' .. count[cid] * 100 .. ' platinum coins por ' .. count[cid] .. ' crystal coins for you?', cid)
			Topic[cid] = 14
		end
	elseif Topic[cid] == 14 then
		if (msgcontains(msg, 'yes') or msgcontains(msg, 'sim')) then
			if doPlayerRemoveItem(cid, 2152, count[cid] * 100) then
				npcHandler:say('Aqui esta.', cid)
				doPlayerAddItem(cid, 2160, count[cid])
			else
				npcHandler:say('Desculpe, voce nao tem platinum coins suficientes.', cid)
			end
		else
			npcHandler:say('Bem, posso ajudar em mais alguma coisa?', cid)
		end
		Topic[cid] = nil
	elseif msgcontains(msg, 'change crystal') then
		npcHandler:say('Quantas crystal coins voce quer trocar por platinum?', cid)
		Topic[cid] = 15
	elseif Topic[cid] == 15 then
		if getCount(msg) == -1 or getCount(msg) == 0 then
			npcHandler:say('Hum, posso ajudar em outra coisa?', cid)
			Topic[cid] = nil
		else
			count[cid] = math.min(500, getCount(msg))
			npcHandler:say('Entao voce quer trocar ' .. count[cid] .. ' of your crystal coins into ' .. count[cid] * 100 .. ' platinum coins for you?', cid)
			Topic[cid] = 16
		end
	elseif Topic[cid] == 16 then
		if (msgcontains(msg, 'yes') or msgcontains(msg, 'sim')) then
			if doPlayerRemoveItem(cid, 2160, count[cid]) then
				npcHandler:say('Aqui esta.', cid)
				doPlayerAddItem(cid, 2152, count[cid] * 100)
			else
				npcHandler:say('Desculpe, voce nao tem crystal coins suficientes.', cid)
			end
		else
			npcHandler:say('Bem, posso ajudar em mais alguma coisa?', cid)
		end
		Topic[cid] = nil
	elseif (msgcontains(msg, 'change') or msgcontains(msg, 'trocar')) then
		npcHandler:say('Existem tres moedas: 100 gold coins valem 1 platinum coin, e 100 platinum coins valem 1 crystal coin. Para trocar, diga {change gold}, {change platinum} ou {change crystal}.', cid)
		Topic[cid] = nil
	elseif msgcontains(msg, 'bank') then
		npcHandler:say('Aqui no Banco Folga trocamos moedas ({change}) e voce acessa sua conta ({deposit}, {withdraw}, {balance}, {transfer}).', cid)
		Topic[cid] = nil
	end
	return true
end
 
npcHandler:setCallback(CALLBACK_GREET, greet)
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new())