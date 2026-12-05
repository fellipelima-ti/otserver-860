-- FolgaOt: hireling (NPC contratado na casa; data/scripts/helblazer/hirelings.lua)
-- As habilidades sao do dono e ficam no banco: folgaot_hireling_skills (1 = banqueiro, 2 = vendedor, 4 = cozinheiro).
local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid)              npcHandler:onCreatureAppear(cid)            end
function onCreatureDisappear(cid)           npcHandler:onCreatureDisappear(cid)         end
function onCreatureSay(cid, type, msg)      npcHandler:onCreatureSay(cid, type, msg)    end
function onThink()                          npcHandler:onThink()                        end

local BANQUEIRO, VENDEDOR, COZINHEIRO = 1, 2, 4
local ST_REFEICAO = 47231

local function habilidades()
	local npc = Npc(getNpcCid())
	if not npc then
		return 0
	end
	local p = npc:getPosition()
	local r = db.storeQuery(string.format("SELECT COALESCE(s.`skills`, 0) AS `skills` FROM `folgaot_hirelings` h LEFT JOIN `folgaot_hireling_skills` s ON s.`player_id` = h.`player_id` WHERE h.`x` = %d AND h.`y` = %d AND h.`z` = %d", p.x, p.y, p.z))
	if not r then
		return 0
	end
	local s = result.getNumber(r, "skills")
	result.free(r)
	return s
end

local function tem(bit)
	return math.floor(habilidades() / bit) % 2 == 1
end

local function formatar(n)
	local s = tostring(math.floor(n))
	local k
	repeat s, k = s:gsub("^(%d+)(%d%d%d)", "%1.%2") until k == 0
	return s
end

local function falar(cid, tipo, message)
	if not npcHandler:isFocused(cid) then
		return false
	end
	local player = Player(cid)
	if not player then
		return false
	end
	local msg = message:lower()
	local s = habilidades()
	local function sabe(bit) return math.floor(s / bit) % 2 == 1 end

	if msg:find("ajuda") or msg:find("help") then
		local t = {}
		if sabe(BANQUEIRO) then t[#t + 1] = "{depositar} <quantia ou tudo>, {sacar} <quantia> e {saldo}" end
		if sabe(VENDEDOR) then t[#t + 1] = "{trade} para comprar suprimentos" end
		if sabe(COZINHEIRO) then t[#t + 1] = "{refeicao} (uma por dia)" end
		npcHandler:say(#t > 0 and ("Eu sei: " .. table.concat(t, "; ") .. ".") or "Ainda nao aprendi nenhuma habilidade. O dono da casa pode comprar na Store (Hirelings).", cid)
		return true
	end

	if msg:find("saldo") or msg:find("balance") then
		if not sabe(BANQUEIRO) then npcHandler:say("Nao sou banqueiro.", cid) return true end
		npcHandler:say("O seu saldo no banco e de " .. formatar(player:getBankBalance()) .. " gold.", cid)
		return true
	end

	local acao, valor = msg:match("^(%a+)%s*(%S*)")
	if acao == "depositar" or acao == "deposit" then
		if not sabe(BANQUEIRO) then npcHandler:say("Nao sou banqueiro.", cid) return true end
		local quantia = (valor == "tudo" or valor == "all" or valor == "") and player:getMoney() or tonumber(valor)
		if not quantia or quantia <= 0 or player:getMoney() < quantia then
			npcHandler:say("Voce nao tem esse dinheiro com voce.", cid)
			return true
		end
		player:removeMoney(quantia)
		player:setBankBalance(player:getBankBalance() + quantia)
		npcHandler:say("Depositei " .. formatar(quantia) .. " gold. Saldo: " .. formatar(player:getBankBalance()) .. " gold.", cid)
		return true
	elseif acao == "sacar" or acao == "withdraw" then
		if not sabe(BANQUEIRO) then npcHandler:say("Nao sou banqueiro.", cid) return true end
		local quantia = tonumber(valor)
		if not quantia or quantia <= 0 or player:getBankBalance() < quantia then
			npcHandler:say("Voce nao tem esse saldo no banco.", cid)
			return true
		end
		player:setBankBalance(player:getBankBalance() - quantia)
		player:addMoney(quantia)
		npcHandler:say("Aqui estao " .. formatar(quantia) .. " gold. Saldo: " .. formatar(player:getBankBalance()) .. " gold.", cid)
		return true
	end

	if msg:find("refeicao") or msg:find("comida") or msg:find("food") then
		if not sabe(COZINHEIRO) then npcHandler:say("Nao sei cozinhar.", cid) return true end
		local hoje = math.floor((os.time() - 3 * 3600) / 86400)
		if player:getStorageValue(ST_REFEICAO) == hoje then
			npcHandler:say("Voce ja comeu hoje. Volte amanha!", cid)
			return true
		end
		player:setStorageValue(ST_REFEICAO, hoje)
		player:addHealth(player:getMaxHealth())
		player:addMana(player:getMaxMana())
		local regen = Condition(CONDITION_REGENERATION, CONDITIONID_DEFAULT)
		regen:setParameter(CONDITION_PARAM_TICKS, 60 * 60 * 1000)
		regen:setParameter(CONDITION_PARAM_HEALTHGAIN, 20)
		regen:setParameter(CONDITION_PARAM_HEALTHTICKS, 2000)
		regen:setParameter(CONDITION_PARAM_MANAGAIN, 20)
		regen:setParameter(CONDITION_PARAM_MANATICKS, 2000)
		regen:setParameter(CONDITION_PARAM_SUBID, 47232)
		player:addCondition(regen)
		player:addItem(2671, 10) -- ham
		player:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
		npcHandler:say("Bom apetite! Vida e mana cheias, regeneracao extra por 1 hora e 10 presuntos para a viagem.", cid)
		return true
	end
	return false
end

-- vendedor: so abre a loja se o dono tiver a habilidade
npcHandler:setCallback(CALLBACK_ONTRADEREQUEST, function(cid)
	if tem(VENDEDOR) then
		return true
	end
	npcHandler:say("Nao sou vendedor. O dono da casa pode me ensinar na Store.", cid)
	return false
end)

local shopModule = ShopModule:new()
npcHandler:addModule(shopModule)
for _, it in ipairs({
	{"health potion", 7618, 45}, {"mana potion", 7620, 50}, {"strong health potion", 7588, 100}, {"strong mana potion", 7589, 80},
	{"great health potion", 7591, 190}, {"great mana potion", 7590, 120}, {"great spirit potion", 8472, 190}, {"ultimate health potion", 8473, 310},
	{"sudden death rune", 2268, 350}, {"ultimate healing rune", 2273, 175}, {"great fireball rune", 2304, 180}, {"avalanche rune", 2274, 180},
	{"explosion rune", 2313, 190}, {"magic wall rune", 2293, 350}, {"blank rune", 2260, 10}, {"brown mushroom", 2789, 10},
}) do
	shopModule:addBuyableItem({it[1]}, it[2], it[3], it[1])
end
shopModule:addSellableItem({"empty potion flask"}, 7636, 5, "empty potion flask")

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, falar)
npcHandler:addModule(FocusModule:new())
