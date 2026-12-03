-- FolgaBot: aba simples no estilo do MageBot (cura, poções, haste, magic shield, runa, treino de mana,
-- atacar, comer e anti-idle). Cada função tem um botão liga/desliga e os valores ficam salvos.
setDefaultTab("FolgaBot")

storage.folgabot = storage.folgabot or {}
local cfg = storage.folgabot

-- padrões por vocação (1/5 sorcerer, 2/6 druid, 3/7 paladin, 4/8 knight)
local v = voc() % 10
local mago = (v == 1 or v == 5 or v == 2 or v == 6)
local function padrao(chave, valor)
	if cfg[chave] == nil then
		cfg[chave] = valor
	end
end
padrao("curaMagia", mago and "exura vita" or (v == 3 or v == 7) and "exura san" or "exura gran")
padrao("curaHp", 60)
padrao("curaLeveMagia", "exura")
padrao("curaLeveHp", 85)
padrao("pocaoVida", 239)   -- great health potion (id do cliente)
padrao("pocaoVidaHp", 45)
padrao("pocaoMana", 238)   -- great mana potion (id do cliente)
padrao("pocaoManaMp", 50)
padrao("hasteMagia", mago and "utani gran hur" or "utani hur")
padrao("treinoMagia", "utevo lux")
padrao("treinoMp", 95)
padrao("runaMagia", mago and "adori vita vis" or "adori gran")
padrao("runaMp", 90)
padrao("ataqueDistancia", 7)

local function numero(txt, atual)
	local n = tonumber(txt)
	return n or atual
end

local function campo(titulo, chave, ehNumero)
	UI.Label(titulo)
	UI.TextEdit(tostring(cfg[chave]), function(widget, texto)
		cfg[chave] = ehNumero and numero(texto, cfg[chave]) or texto
	end)
end

local function titulo(texto)
	UI.Separator()
	local l = UI.Label(texto)
	l:setColor("#e0aa48")
end

titulo("CURA")
macro(200, "Cura forte (magia)", function()
	if hppercent() <= cfg.curaHp then
		say(cfg.curaMagia)
		delay(900)
	end
end)
campo("Magia da cura forte:", "curaMagia")
campo("Usar com vida abaixo de (%):", "curaHp", true)
macro(200, "Cura leve (magia)", function()
	if hppercent() <= cfg.curaLeveHp and hppercent() > cfg.curaHp then
		say(cfg.curaLeveMagia)
		delay(900)
	end
end)
campo("Magia da cura leve:", "curaLeveMagia")
campo("Usar com vida abaixo de (%):", "curaLeveHp", true)

titulo("POÇÕES")
macro(200, "Poção de vida", function()
	if hppercent() <= cfg.pocaoVidaHp then
		usewith(cfg.pocaoVida, player)
		delay(900)
	end
end)
campo("Id da poção de vida (239 great, 7643 ultimate):", "pocaoVida", true)
campo("Usar com vida abaixo de (%):", "pocaoVidaHp", true)
macro(200, "Poção de mana", function()
	if manapercent() <= cfg.pocaoManaMp then
		usewith(cfg.pocaoMana, player)
		delay(900)
	end
end)
campo("Id da poção de mana (238 great, 268 normal):", "pocaoMana", true)
campo("Usar com mana abaixo de (%):", "pocaoManaMp", true)

titulo("SUPORTE")
macro(500, "Haste automático", function()
	if not hasHaste() and not isInPz() then
		say(cfg.hasteMagia)
		delay(1500)
	end
end)
campo("Magia de haste:", "hasteMagia")
macro(500, "Magic shield (utamo vita)", function()
	if not hasManaShield() and not isInPz() then
		say("utamo vita")
		delay(1500)
	end
end)

titulo("ATAQUE")
macro(300, "Atacar o monstro mais perto", function()
	if g_game.isAttacking() then
		return
	end
	local p = pos()
	local alvo, menor = nil, 99
	for _, c in ipairs(getSpectators()) do
		if c:isMonster() and c:getHealthPercent() > 0 and c:getPosition().z == p.z then
			local d = math.max(math.abs(c:getPosition().x - p.x), math.abs(c:getPosition().y - p.y))
			if d <= cfg.ataqueDistancia and d < menor then
				alvo, menor = c, d
			end
		end
	end
	if alvo then
		attack(alvo)
	end
end)
campo("Distância máxima (sqm):", "ataqueDistancia", true)

titulo("TREINO")
macro(1000, "Treinar mana (gastar mana cheia)", function()
	if manapercent() >= cfg.treinoMp then
		say(cfg.treinoMagia)
	end
end)
campo("Magia do treino:", "treinoMagia")
campo("Com mana acima de (%):", "treinoMp", true)
macro(1000, "Fazer runa", function()
	if manapercent() >= cfg.runaMp then
		say(cfg.runaMagia)
	end
end)
campo("Magia da runa (precisa de blank rune na mão):", "runaMagia")
campo("Com mana acima de (%):", "runaMp", true)

titulo("OUTROS")
local comidas = {3582, 3577, 3600, 3601, 3585, 3725, 3583, 3578}
macro(60000, "Comer automático", function()
	for _, id in ipairs(comidas) do
		if findItem(id) then
			use(id)
			return
		end
	end
end)
macro(4 * 60 * 1000, "Anti-idle (não ser desconectado)", function()
	turn(math.random(0, 3))
end)
UI.Separator()
UI.Label("Dica: o TargetBot e o CaveBot (abas Target e Cave) fazem rotas e loot avançado.")
