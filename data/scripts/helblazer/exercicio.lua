--[[
	FolgaOt - treino com armas de exercicio (como no Tibia atual; adaptado de
	data/scripts/actions/items/exercise_training_weapons.lua do Canary)

	Use a arma de exercicio (Store, categoria Treino) num boneco de exercicio: o personagem treina a skill da arma
	sozinho, a cada golpe, ate as cargas acabarem ou ele sair de perto. So em area protegida.
	Bonecos: o exercise dummy normal (Centro de Treino e cidade VIP, criados pelo servidor ao ligar) e os bonecos de
	casa da Store (Ferumbras, Demon e Monk), que dao 10% a mais e so funcionam para quem esta dentro da casa.
]]

local ESPERA = 10 -- segundos entre um treino e outro
local VELOCIDADE = 1.0 -- multiplica a velocidade (0.5 = metade do tempo entre golpes)

-- id do servidor = id do Canary + 20000
local ARMAS = {
	[48552] = {skill = SKILL_SWORD}, [55279] = {skill = SKILL_SWORD}, [55285] = {skill = SKILL_SWORD},
	[48553] = {skill = SKILL_AXE}, [55280] = {skill = SKILL_AXE}, [55286] = {skill = SKILL_AXE},
	[48554] = {skill = SKILL_CLUB}, [55281] = {skill = SKILL_CLUB}, [55287] = {skill = SKILL_CLUB},
	[64065] = {skill = SKILL_SHIELD}, [64066] = {skill = SKILL_SHIELD}, [64067] = {skill = SKILL_SHIELD},
	[48556] = {skill = SKILL_MAGLEVEL, efeito = CONST_ANI_SMALLICE, longe = true},
	[55283] = {skill = SKILL_MAGLEVEL, efeito = CONST_ANI_SMALLICE, longe = true},
	[55289] = {skill = SKILL_MAGLEVEL, efeito = CONST_ANI_SMALLICE, longe = true},
	[48555] = {skill = SKILL_DISTANCE, efeito = CONST_ANI_SIMPLEARROW, longe = true},
	[55282] = {skill = SKILL_DISTANCE, efeito = CONST_ANI_SIMPLEARROW, longe = true},
	[55288] = {skill = SKILL_DISTANCE, efeito = CONST_ANI_SIMPLEARROW, longe = true},
	[48557] = {skill = SKILL_MAGLEVEL, efeito = CONST_ANI_FIRE, longe = true},
	[55284] = {skill = SKILL_MAGLEVEL, efeito = CONST_ANI_FIRE, longe = true},
	[55290] = {skill = SKILL_MAGLEVEL, efeito = CONST_ANI_FIRE, longe = true},
}

-- boneco -> % de treino (os de casa dao 10% a mais)
local BONECOS = {[48558] = 100, [48565] = 100, [48559] = 110, [48560] = 110, [48561] = 110, [48562] = 110, [48563] = 110, [48564] = 110}

-- bonecos publicos criados ao ligar: na frente do Centro de Treino (Thais) e na cidade VIP
local PUBLICOS = {Position(32369, 32241, 7), Position(159, 387, 6)}

local treinando = {} -- [id do jogador] = {evento, arma (uid), boneco (pos), bonecoId}
local espera = {}

local function parar(pid, texto)
	local t = treinando[pid]
	if t and t.evento then
		stopEvent(t.evento)
	end
	treinando[pid] = nil
	local p = Player(pid)
	if p and texto then
		p:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Treino] " .. texto)
	end
end

local function zonaProtegida(pos)
	local tile = Tile(pos)
	return tile and tile:hasFlag(TILESTATE_PROTECTIONZONE)
end

local function golpe(pid)
	local p = Player(pid)
	local t = treinando[pid]
	if not p or not t then
		return parar(pid)
	end
	local tile = Tile(t.boneco)
	if not tile or not tile:getItemById(t.bonecoId) then
		return parar(pid, "O boneco saiu do lugar, o treino parou.")
	end
	if not zonaProtegida(p:getPosition()) then
		return parar(pid, "Voce saiu da area protegida, o treino parou.")
	end
	local arma = p:getItemById(t.armaId, true)
	if not arma then
		return parar(pid, "A arma de exercicio precisa estar com voce. O treino parou.")
	end
	local info = ARMAS[t.armaId]
	if not info.longe and p:getPosition():getDistance(t.boneco) > 1 then
		return parar(pid, "Voce se afastou do boneco, o treino parou.")
	end
	local taxa = BONECOS[t.bonecoId] / 100
	if info.skill == SKILL_MAGLEVEL then
		p:addManaSpent(math.floor(600 * taxa))
	else
		p:addSkillTries(info.skill, math.floor(7 * taxa + 0.5))
	end
	t.boneco:sendMagicEffect(CONST_ME_HITAREA)
	if info.efeito then
		p:getPosition():sendDistanceEffect(t.boneco, info.efeito)
	end
	local cargas = arma:getCharges()
	if cargas <= 1 then
		arma:remove(1)
		return parar(pid, "A sua arma de exercicio acabou.")
	end
	arma:setAttribute(ITEM_ATTRIBUTE_CHARGES, cargas - 1)
	local intervalo = p:getVocation():getAttackSpeed()
	t.evento = addEvent(golpe, math.max(500, math.floor(intervalo * VELOCIDADE)), pid)
end

local usar = Action()
function usar.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if not target or type(target) ~= "userdata" or not target:isItem() or not BONECOS[target:getId()] then
		return false
	end
	local pid = player:getId()
	if treinando[pid] then
		player:sendCancelMessage("Voce ja esta treinando.")
		return true
	end
	local info = ARMAS[item:getId()]
	local alvo = target:getPosition()
	if not info.longe and player:getPosition():getDistance(alvo) > 1 then
		player:sendCancelMessage("Chegue perto do boneco.")
		return true
	end
	if not zonaProtegida(player:getPosition()) then
		player:sendCancelMessage("O treino so funciona em area protegida.")
		return true
	end
	local casaBoneco = Tile(alvo):getHouse()
	if casaBoneco and Tile(player:getPosition()):getHouse() ~= casaBoneco then
		player:sendCancelMessage("Voce precisa estar dentro da casa para usar este boneco.")
		return true
	end
	if (espera[pid] or 0) > os.time() then
		player:sendCancelMessage(string.format("Espere %d segundos para treinar de novo.", espera[pid] - os.time()))
		return true
	end
	espera[pid] = os.time() + ESPERA
	treinando[pid] = {armaId = item:getId(), boneco = alvo, bonecoId = target:getId()}
	treinando[pid].evento = addEvent(golpe, 0, pid)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Treino] Voce comecou a treinar no boneco de exercicio. Para parar, ande para longe ou saia da area protegida.")
	return true
end
for id, info in pairs(ARMAS) do
	usar:id(id)
end
usar:allowFarUse(true)
usar:register()

local logout = CreatureEvent("FolgaOtExercicioLogout")
function logout.onLogout(player)
	parar(player:getId())
	return true
end
logout:register()

local login = CreatureEvent("FolgaOtExercicioLogin")
function login.onLogin(player)
	player:registerEvent("FolgaOtExercicioLogout")
	return true
end
login:register()

-- bonecos publicos
local iniciar = GlobalEvent("FolgaOtExercicioBonecos")
function iniciar.onStartup()
	local feitos = {}
	for _, c in ipairs(PUBLICOS) do
		for raio = 2, 6 do
			local achou = false
			for dy = -raio, raio do
				for dx = -raio, raio do
					if not achou and math.max(math.abs(dx), math.abs(dy)) == raio then
						local p = Position(c.x + dx, c.y + dy, c.z)
						local t = Tile(p)
						if t and t:getGround() and t:getItemCount() == 0 and t:getCreatureCount() == 0 and t:hasFlag(TILESTATE_PROTECTIONZONE)
								and not t:hasFlag(TILESTATE_BLOCKSOLID) and not t:hasFlag(TILESTATE_HOUSE) and not t:hasFlag(TILESTATE_FLOORCHANGE) then
							local b = Game.createItem(48558, 1, p)
							if b then
								feitos[#feitos + 1] = p.x .. "," .. p.y .. "," .. p.z
								achou = true
							end
						end
					end
				end
			end
			if achou then break end
		end
	end
	print(">> [Treino] bonecos de exercicio em " .. table.concat(feitos, " / "))
	return true
end
iniciar:register()
