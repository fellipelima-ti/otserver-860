-- FolgaOt: comidas do Tibia atual que o data/actions/scripts/other/food.lua nao conhecia (tabela do Canary,
-- ids do servidor). {tempo de comida, fala}; mesma regra do food.lua (cheio a partir de 20 minutos).
local COMIDAS = {
	[2328] = {6, "Gulp."},
	[7966] = {15, "Mmmm."},
	[8111] = {2, "Crunch."},
	[32310] = {20, "Crunch."},
	[33992] = {55, "Munch."},
	[34084] = {14, "Urgh."},
	[34085] = {15, "Munch."},
	[34681] = {60, "Mmmm."},
	[36103] = {33, "Munch."},
	[37457] = {10, "Urgh."},
	[37820] = {15, "Smack."},
	[37821] = {12, "Smack."},
	[40310] = {4, "Mmmm."},
	[41143] = {10, "Munch."},
	[41144] = {15, "Slurp."},
	[41145] = {15, "Burp."},
	[41146] = {25, "Chomp."},
	[42185] = {8, "Yum."},
	[42187] = {25, "Chomp."},
	[43535] = {30, "Mmmm."},
	[43545] = {30, "Mmmm."},
	[44382] = {20, "Urgh."},
	[44383] = {10, "Gulp."},
	[44396] = {60, "Mmmm."},
	[44948] = {10, "Slurp."},
	[45692] = {15, "Mmmmm!"},
	[50198] = {40, "Mmmmm!"},
	[50202] = {15, "Slurp."},
	[51560] = {40, "Slurp."},
	[52069] = {15, "Slurp."},
}

local comer = Action()
function comer.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local food = COMIDAS[item.itemid]
	if not food then
		return false
	end
	local condition = player:getCondition(CONDITION_REGENERATION, CONDITIONID_DEFAULT)
	if condition and math.floor(condition:getTicks() / 1000 + (food[1] * 12)) >= 1200 then
		player:sendTextMessage(MESSAGE_STATUS_SMALL, "You are full.")
	else
		player:feed(food[1] * 12)
		player:say(food[2], TALKTYPE_MONSTER_SAY)
		item:remove(1)
	end
	return true
end
for id in pairs(COMIDAS) do
	comer:id(id)
end
comer:register()
