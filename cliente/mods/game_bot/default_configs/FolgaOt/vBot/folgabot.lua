-- FolgaBot: aba no estilo do MageBot, em português. Painéis como no MageBot:
-- Cura/Proteção, Hotkeys editáveis, Ataque/Caça, CaveBot, Curar amigo, Runemaker, Especiais e Alarmes.
-- Cada função tem um botão liga/desliga e os valores ficam salvos (padrões por vocação).
-- Rotas (Record/Start/Stop) e lista de monstros/loot: abas CaveBot e TargetBot do vBot.
setDefaultTab("FolgaBot")
local versao = UI.Label("FolgaBot v2 (paineis do MageBot)")
versao:setColor("#7fd67f")

storage.folgabot = storage.folgabot or {}
local cfg = storage.folgabot

-- vocação: 1/5 sorcerer, 2/6 druid, 3/7 paladin, 4/8 knight
local v = voc() % 10
local sorc, druid = (v == 1 or v == 5), (v == 2 or v == 6)
local paladin, knight = (v == 3 or v == 7), (v == 4 or v == 8)
local mago = sorc or druid

local function padrao(chave, valor)
	if cfg[chave] == nil then
		cfg[chave] = valor
	end
end

-- ids do cliente
local RUNA = {sd = 3155, uh = 3160, ih = 3152, para = 3165, gfb = 3191, explo = 3200, mwall = 3180, avalanche = 3161}
local SSA, MIGHT = 3081, 3048

-- cura em 3 níveis (como Light / Medium / Heavy do MageBot)
padrao("curaLeve", "exura")
padrao("curaLeveHp", 90)
padrao("curaLeveMp", 20)
padrao("curaMedia", mago and "exura gran" or paladin and "exura gran" or "exura")
padrao("curaMediaHp", 70)
padrao("curaMediaMp", 70)
padrao("curaForte", mago and "exura vita" or paladin and "exura san" or "exura gran ico")
padrao("curaForteHp", 45)
padrao("curaForteMp", 160)
padrao("curaIntervalo", 1000)    -- heal timer (ms)
padrao("pocaoVida", 239)         -- great health potion
padrao("pocaoVidaHp", 50)
padrao("pocaoMana", 238)         -- great mana potion
padrao("pocaoManaMp", 50)
padrao("pocaoIntervalo", 1000)   -- potion timer (ms)
padrao("uhHp", 35)
padrao("paralisiaMagia", mago and "utani hur" or "exura")
-- hotkeys editáveis (como no MageBot)
padrao("hotkeys", {
	{tecla = "Insert", acao = "FOLLOW"},
	{tecla = "End", acao = sorc and "exori vis" or druid and "exori frigo" or paladin and "exori san" or "exori"},
	{tecla = "PageDown", acao = "SDMAX"},
	{tecla = "PageUp", acao = "exani hur up"},
	{tecla = "Home", acao = "UHMAX"},
	{tecla = "Delete", acao = "MWALL"},
	{tecla = "Numpad0", acao = "AUTOSSA"},
	{tecla = "Numpad1", acao = "PARAMAX"},
})
-- ataque e caça
padrao("ataqueDistancia", 7)
padrao("ataqueLista", "")
padrao("runaAlvo", RUNA.sd)
padrao("runaAlvoIntervalo", 2000)    -- fire timer (ms)
padrao("magiaAlvo", sorc and "exori vis" or druid and "exori frigo" or paladin and "exori san" or "exori ico")
padrao("magiaAlvoMp", 30)
padrao("magiaAlvoIntervalo", 2000)
padrao("magiaArea", sorc and "exevo gran mas vis" or druid and "exevo gran mas frigo" or paladin and "exevo mas san" or "exori gran")
padrao("magiaAreaMonstros", 3)
padrao("magiaAreaMp", 40)
padrao("lider", "")
padrao("amigos", "")
-- curar amigo
padrao("amigoNomes", "")
padrao("amigoHp", 60)
padrao("amigoModo", druid and "sio" or "uh")
-- runemaker e treino
padrao("treinoMagia", "utevo lux")
padrao("treinoMp", 95)
padrao("runaMagia", mago and "adori vita vis" or "adori gran")
padrao("runaMp", 90)
-- especiais
padrao("hasteMagia", mago and "utani gran hur" or "utani hur")
padrao("ssaHp", 40)
padrao("alarmeHp", 30)

-- ------------------------------------------------------------------ ajudantes de tela
local function numero(txt, atual)
	return tonumber(txt) or atual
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

local function lista(txt)
	local t = {}
	for nome in string.gmatch(txt or "", "[^,]+") do
		nome = nome:match("^%s*(.-)%s*$"):lower()
		if nome ~= "" then
			t[nome] = true
		end
	end
	return t
end

local function vazia(t)
	for _ in pairs(t) do
		return false
	end
	return true
end

local function distancia(a, b)
	return math.max(math.abs(a.x - b.x), math.abs(a.y - b.y))
end

local function alvoAtual()
	return g_game.isAttacking() and g_game.getAttackingCreature() or nil
end

-- outro jogador na tela que não é amigo, líder nem da party
local function playerEstranho()
	local amigos = lista(cfg.amigos)
	amigos[cfg.lider:lower()] = true
	for _, c in ipairs(getSpectators()) do
		if c:isPlayer() and not c:isLocalPlayer() and not amigos[c:getName():lower()] and c:getShield() < 3 then
			return c
		end
	end
	return nil
end

-- ------------------------------------------------------------------ CURA / PROTEÇÃO
titulo("CURA / PROTEÇÃO")
local ultimaCura, ultimaPocao = 0, 0
macro(100, "Cura por magia (leve, média e forte)", function()
	if now - ultimaCura < cfg.curaIntervalo then
		return
	end
	local hp, mp = hppercent(), mana()
	local magia
	if hp <= cfg.curaForteHp and mp >= cfg.curaForteMp then
		magia = cfg.curaForte
	elseif hp <= cfg.curaMediaHp and mp >= cfg.curaMediaMp then
		magia = cfg.curaMedia
	elseif hp <= cfg.curaLeveHp and mp >= cfg.curaLeveMp then
		magia = cfg.curaLeve
	end
	if magia then
		say(magia)
		ultimaCura = now
	end
end)
campo("Forte (heavy): magia", "curaForte")
campo("  vida abaixo de (%)", "curaForteHp", true)
campo("  mana mínima", "curaForteMp", true)
campo("Média (medium): magia", "curaMedia")
campo("  vida abaixo de (%)", "curaMediaHp", true)
campo("  mana mínima", "curaMediaMp", true)
campo("Leve (light): magia", "curaLeve")
campo("  vida abaixo de (%)", "curaLeveHp", true)
campo("  mana mínima", "curaLeveMp", true)
campo("Intervalo entre curas (heal timer, ms)", "curaIntervalo", true)

macro(100, "Poção de vida", function()
	if hppercent() <= cfg.pocaoVidaHp and now - ultimaPocao >= cfg.pocaoIntervalo then
		usewith(cfg.pocaoVida, player)
		ultimaPocao = now
	end
end)
campo("Id da poção de vida (239 great, 7643 ultimate)", "pocaoVida", true)
campo("  vida abaixo de (%)", "pocaoVidaHp", true)
macro(100, "Poção de mana", function()
	if manapercent() <= cfg.pocaoManaMp and hppercent() > cfg.pocaoVidaHp and now - ultimaPocao >= cfg.pocaoIntervalo then
		usewith(cfg.pocaoMana, player)
		ultimaPocao = now
	end
end)
campo("Id da poção de mana (238 great, 268 normal)", "pocaoMana", true)
campo("  mana abaixo de (%)", "pocaoManaMp", true)
campo("Intervalo entre poções (potion timer, ms)", "pocaoIntervalo", true)

macro(200, "UH em mim (vida muito baixa)", function()
	if hppercent() <= cfg.uhHp and now - ultimaPocao >= cfg.pocaoIntervalo then
		usewith(RUNA.uh, player)
		ultimaPocao = now
	end
end)
campo("  vida abaixo de (%)", "uhHp", true)
macro(300, "Curar paralisia", function()
	if isParalyzed() then
		say(cfg.paralisiaMagia)
		delay(1000)
	end
end)
campo("  magia (utani hur, exura...)", "paralisiaMagia")

-- ------------------------------------------------------------------ HOTKEYS EDITÁVEIS
titulo("HOTKEYS EDITÁVEIS")
UI.Label("Ações: FOLLOW, SDMAX, UHMAX, PARAMAX, GFBMAX, EXPLOMAX, MWALL (no cursor), AUTOSSA, ATACAR, ou qualquer magia/fala.")

local function runaNoAlvo(id)
	local alvo = alvoAtual()
	if alvo then
		usewith(id, alvo)
	end
end

local acoes = {
	FOLLOW = function()
		local alvo = alvoAtual() or (cfg.lider ~= "" and getCreatureByName(cfg.lider))
		if alvo then
			g_game.follow(alvo)
		end
	end,
	SDMAX = function() runaNoAlvo(RUNA.sd) end,
	PARAMAX = function() runaNoAlvo(RUNA.para) end,
	GFBMAX = function() runaNoAlvo(RUNA.gfb) end,
	EXPLOMAX = function() runaNoAlvo(RUNA.explo) end,
	UHMAX = function() usewith(RUNA.uh, player) end,
	MWALL = function()
		local tile = getTileUnderCursor()
		if tile then
			usewith(RUNA.mwall, tile:getTopUseThing())
		end
	end,
	AUTOSSA = function()
		local neck = getNeck()
		if not neck or neck:getId() ~= SSA then
			moveToSlot(SSA, InventorySlotNeck)
		end
	end,
	ATACAR = function()
		local p, alvo, menor = pos(), nil, 99
		for _, c in ipairs(getSpectators()) do
			if c:isMonster() and c:getPosition().z == p.z and distancia(c:getPosition(), p) < menor then
				alvo, menor = c, distancia(c:getPosition(), p)
			end
		end
		if alvo then
			attack(alvo)
		end
	end,
}

local function chatAberto()
	local console = modules.game_console
	return console and console.isChatEnabled and console.isChatEnabled()
end

local hotkeysLigadas = macro(60000, "Hotkeys editáveis ligadas", function() end)
onKeyPress(function(tecla)
	if hotkeysLigadas:isOff() then
		return
	end
	for _, h in ipairs(cfg.hotkeys) do
		if h.tecla ~= "" and h.tecla:lower() == tecla:lower() then
			-- com o chat aberto, letras e números vão para o chat
			if chatAberto() and tecla:len() == 1 then
				return
			end
			local acao = acoes[h.acao:upper()]
			if acao then
				acao()
			elseif h.acao ~= "" then
				say(h.acao)
			end
			return
		end
	end
end)
for i, h in ipairs(cfg.hotkeys) do
	UI.Label("Hotkey " .. i .. ": tecla (Insert, End, F5, Numpad0...) e ação")
	UI.TextEdit(h.tecla, function(widget, texto) h.tecla = texto end)
	UI.TextEdit(h.acao, function(widget, texto) h.acao = texto end)
end

-- ------------------------------------------------------------------ ATAQUE / CAÇA
titulo("ATAQUE / CAÇA")
macro(300, "Atacar automático (monstro mais perto)", function()
	if g_game.isAttacking() then
		return
	end
	local p = pos()
	local nomes = lista(cfg.ataqueLista)
	local temLista = not vazia(nomes)
	local alvo, menor = nil, 99
	for _, c in ipairs(getSpectators()) do
		if c:isMonster() and c:getHealthPercent() > 0 and c:getPosition().z == p.z
				and (not temLista or nomes[c:getName():lower()]) then
			local d = distancia(c:getPosition(), p)
			if d <= cfg.ataqueDistancia and d < menor then
				alvo, menor = c, d
			end
		end
	end
	if alvo then
		attack(alvo)
	end
end)
campo("Distância máxima (range, sqm)", "ataqueDistancia", true)
campo("Só estes monstros (vírgula; vazio = todos)", "ataqueLista")

local ultimaRuna = 0
macro(100, "Runa no alvo (fire timer)", function()
	local alvo = alvoAtual()
	if alvo and now - ultimaRuna >= cfg.runaAlvoIntervalo and distancia(alvo:getPosition(), pos()) <= 7 then
		usewith(cfg.runaAlvo, alvo)
		ultimaRuna = now
	end
end)
campo("Id da runa (3155 SD, 3191 GFB, 3200 explosion, 3161 avalanche)", "runaAlvo", true)
campo("  intervalo (ms)", "runaAlvoIntervalo", true)

local ultimaMagia = 0
macro(100, "Magia de ataque no alvo", function()
	local alvo = alvoAtual()
	if alvo and now - ultimaMagia >= cfg.magiaAlvoIntervalo and manapercent() >= cfg.magiaAlvoMp
			and distancia(alvo:getPosition(), pos()) <= 3 then
		say(cfg.magiaAlvo)
		ultimaMagia = now
	end
end)
campo("  magia (exori vis, exori san...)", "magiaAlvo")
campo("  mana mínima (%)", "magiaAlvoMp", true)
campo("  intervalo (ms)", "magiaAlvoIntervalo", true)

macro(500, "Magia em área com vários monstros perto", function()
	if manapercent() < cfg.magiaAreaMp or isInPz() then
		return
	end
	local n, p = 0, pos()
	for _, c in ipairs(getSpectators()) do
		if c:isMonster() and c:getPosition().z == p.z and distancia(c:getPosition(), p) <= 3 then
			n = n + 1
		end
	end
	if n >= cfg.magiaAreaMonstros then
		say(cfg.magiaArea)
		delay(2000)
	end
end)
campo("  magia (exevo gran mas vis, exori gran...)", "magiaArea")
campo("  com pelo menos (monstros)", "magiaAreaMonstros", true)
campo("  mana mínima (%)", "magiaAreaMp", true)

local ultimoAlvo = nil
onAttackingCreatureChange(function(creature)
	if creature then
		ultimoAlvo = creature:getId()
	end
end)
macro(200, "Segurar ataque (volta a atacar o mesmo alvo)", function()
	if g_game.isAttacking() or not ultimoAlvo then
		return
	end
	local c = getCreatureById(ultimoAlvo)
	if c and c:getHealthPercent() > 0 and c:getPosition().z == posz() then
		attack(c)
	else
		ultimoAlvo = nil
	end
end)

macro(500, "Seguir líder (auto follow)", function()
	if cfg.lider == "" then
		return
	end
	local l = getCreatureByName(cfg.lider)
	if l and g_game.getFollowingCreature() ~= l and not g_game.isAttacking() then
		g_game.follow(l)
	end
end)
campo("Nome do líder", "lider")

-- ------------------------------------------------------------------ CAVEBOT
titulo("CAVEBOT")
UI.Label("Rotas: aba CaveBot (Record grava o caminho, Start/Stop). Monstros e loot: aba TargetBot.")
UI.Button("Liga/desliga CaveBot", function()
	if CaveBot then
		CaveBot.setOn(not CaveBot.isOn())
	end
end)
UI.Button("Liga/desliga TargetBot", function()
	if TargetBot then
		TargetBot.setOn(not TargetBot.isOn())
	end
end)
local pausadoPorPlayer = false
macro(500, "Evitar players (pausa o CaveBot)", function()
	if not CaveBot then
		return
	end
	if playerEstranho() then
		if CaveBot.isOn() then
			CaveBot.setOff()
			pausadoPorPlayer = true
		end
	elseif pausadoPorPlayer then
		CaveBot.setOn()
		pausadoPorPlayer = false
	end
end)
campo("Amigos (vírgula; não contam como estranhos)", "amigos")

-- ------------------------------------------------------------------ CURAR AMIGO
titulo("CURAR AMIGO (HEAL FRIEND)")
local ultimaAmigo = 0
macro(200, "Curar amigos da lista", function()
	if now - ultimaAmigo < 1000 then
		return
	end
	local nomes = lista(cfg.amigoNomes)
	if vazia(nomes) then
		return
	end
	local p = pos()
	for _, c in ipairs(getSpectators()) do
		if c:isPlayer() and not c:isLocalPlayer() and nomes[c:getName():lower()] and c:getHealthPercent() <= cfg.amigoHp
				and c:getPosition().z == p.z and distancia(c:getPosition(), p) <= 7 then
			local modo = cfg.amigoModo:lower()
			if modo == "sio" then
				say('exura sio "' .. c:getName())
			elseif modo == "pot" then
				usewith(cfg.pocaoVida, c)
			else
				usewith(RUNA.uh, c)
			end
			ultimaAmigo = now
			return
		end
	end
end)
campo("Amigos (nomes separados por vírgula)", "amigoNomes")
campo("  vida abaixo de (%)", "amigoHp", true)
campo("  como curar: sio, uh ou pot", "amigoModo")

-- ------------------------------------------------------------------ RUNEMAKER
titulo("RUNEMAKER / TREINO")
macro(1000, "Fazer runa", function()
	if manapercent() >= cfg.runaMp then
		say(cfg.runaMagia)
	end
end)
campo("Magia da runa (precisa de blank rune na mão)", "runaMagia")
campo("  com mana acima de (%)", "runaMp", true)
macro(1000, "Treinar mana (gastar mana cheia)", function()
	if manapercent() >= cfg.treinoMp then
		say(cfg.treinoMagia)
	end
end)
campo("Magia do treino", "treinoMagia")
campo("  com mana acima de (%)", "treinoMp", true)
macro(1000, "Autolog (sair se aparecer player estranho)", function()
	if playerEstranho() and not isInFight() then
		g_game.safeLogout()
	end
end)
local comidas = {3582, 3577, 3600, 3601, 3585, 3725, 3583, 3578}
macro(60000, "Comer automático (auto eat)", function()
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

-- ------------------------------------------------------------------ ESPECIAIS
titulo("ESPECIAIS")
macro(500, "Auto haste (utani hur / gran hur)", function()
	if not hasHaste() and not isInPz() then
		say(cfg.hasteMagia)
		delay(1500)
	end
end)
campo("  magia de haste", "hasteMagia")
macro(500, "Auto magic shield (utamo vita)", function()
	if not hasManaShield() and not isInPz() then
		say("utamo vita")
		delay(1500)
	end
end)
macro(500, "SSA com vida baixa (auto SSA)", function()
	local neck = getNeck()
	if hppercent() <= cfg.ssaHp and (not neck or neck:getId() ~= SSA) and findItem(SSA) then
		moveToSlot(SSA, InventorySlotNeck)
		delay(1000)
	end
end)
campo("  vida abaixo de (%)", "ssaHp", true)
local luz = macro(1000, "Luz total (enxergar no escuro)", function()
	local mapa = modules.game_interface.getMapPanel()
	if mapa then
		mapa:setDrawLights(false)
	end
end)
-- ao desligar, volta a luz normal
local desligarLuz = luz.setOff
luz.setOff = function(val)
	desligarLuz(val)
	local mapa = modules.game_interface.getMapPanel()
	if mapa and luz.isOff() then
		mapa:setDrawLights(true)
	end
end

-- ------------------------------------------------------------------ ALARMES
titulo("ALARMES")
macro(1000, "Alarme: player estranho na tela", function()
	if playerEstranho() then
		playAlarm()
	end
end)
macro(1000, "Alarme: vida baixa", function()
	if hppercent() <= cfg.alarmeHp then
		playAlarm()
	end
end)
campo("  vida abaixo de (%)", "alarmeHp", true)
local alarmeAtaque = macro(60000, "Alarme: atacado por player", function() end)
onTextMessage(function(modo, texto)
	if alarmeAtaque:isOff() then
		return
	end
	local quem = texto:match("due to an attack by (.+)%.$") or texto:match("por um ataque de (.+)%.$")
	if quem then
		local c = getCreatureByName(quem)
		if c and c:isPlayer() then
			playAlarm()
		end
	end
end)
UI.Label("Mais opções: abas HealBot, Conditions, AttackBot, Combo, Equipper e Alarms do vBot.")
UI.Separator()
