-- FolgaOt: !poi mostra o progresso do jogador na The Pits of Inferno (tronos, alavancas e chefes)
local TRONOS = {
	{"Infernatil", "ThroneInfernatil", 1}, {"Tafariel", "ThroneTafariel", 1}, {"Verminor", "ThroneVerminor", 1},
	{"Apocalypse", "ThroneApocalypse", 1}, {"Bazir", "ThroneBazir", 1}, {"Ashfalor", "ThroneAshfalor", 1}, {"Pumin", "ThronePumin", 10},
}
local CHEFES = {"Massacre", "Dracola", "The Imperor", "Mr. Punish", "Countess Sorrow", "The Plasmother", "The Handmaiden"}

local cmd = TalkAction("!poi")
function cmd.onSay(player, words, param)
	local linhas = {"The Pits of Inferno (level 80+)", "", "Tronos dos sete principes (toque cada um para passar pelas portas da sala do tesouro):"}
	local feitos = 0
	for _, t in ipairs(TRONOS) do
		local ok = player:getStorageValue(QS["Storage.Quest.U7_9.ThePitsOfInferno." .. t[2]]) == t[3]
		feitos = feitos + (ok and 1 or 0)
		linhas[#linhas + 1] = string.format("  %s %s", ok and "[ok]" or "[  ]", t[1])
	end
	linhas[#linhas + 1] = string.format("  %d de 7 tronos.", feitos)
	linhas[#linhas + 1] = ""
	local alavancas = math.max(0, QC.gsv(QS["GlobalStorage.PitsOfInfernoLevers"]))
	linhas[#linhas + 1] = string.format("As 15 alavancas (em ordem, abrem o caminho para os tronos): %d de 15 puxadas agora.", alavancas)
	linhas[#linhas + 1] = ""
	local vivos = {}
	for _, c in ipairs(CHEFES) do
		if Creature(c) then vivos[#vivos + 1] = c end
	end
	linhas[#linhas + 1] = "Ruthless Seven (um desperta a cada 4 horas): " .. (#vivos > 0 and ("acordado agora: " .. table.concat(vivos, ", ")) or "nenhum acordado agora")
	linhas[#linhas + 1] = ""
	linhas[#linhas + 1] = "Entrada: portal da Pits of Inferno (32801, 32330, andar 12). Baus: Arcane Staff, Avenger,"
	linhas[#linhas + 1] = "Arbalest, Stuffed Dragon, Frozen Starlight, 100 platinum coins e mais."
	player:showTextDialog(1950, table.concat(linhas, "\n"))
	return false
end
cmd:register()
