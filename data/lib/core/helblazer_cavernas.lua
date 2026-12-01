--[[
	FolgaOt - as 6 hunts VIP (portais espalhados em volta de Rhyves; o Jai da Boavista conta onde fica cada um)
	Para abrir uma hunt: ponha o destino (Position) e, se quiser, o nome e o level minimo.
	Enquanto o destino for nil, o portal avisa "em breve". O Jai da Boavista le esta lista.
	Portais: action id 47901 a 47906 (tools/criar_folgaria.py). Script: data/scripts/helblazer/cavernas.lua
]]

FOLGARIA_CAVERNAS = {
	[1]  = {nome = "Cave das Almas", level = 300, destino = Position(1355, 1156, 8)},
	[2]  = {nome = "Cave das Medusas", level = 200, destino = Position(1612, 1155, 8)},
	[3]  = {nome = "Boquinhas da Felicidade", level = 350, destino = Position(1884, 1176, 8)},
	[4]  = {nome = "Vem pra Melhor", level = 400, destino = Position(2136, 1170, 8)},
	[5]  = {nome = "Sou de Isave", level = 450, destino = Position(2409, 1185, 8)},
	[6]  = {nome = "Vem ser Feliz", level = 200, destino = Position(2602, 1199, 8)},
}

-- onde fica o portal de cada hunt (tools/vip_rhyves.py, PORTAIS)
FOLGARIA_PORTAIS_ONDE = {
	[1] = "na caverna das mumias, ao sul de Rhyves, bem la embaixo",
	[2] = "no alto da montanha dos Cyclops, ao sul de Rhyves",
	[3] = "na casinha de madeira da ilha dos elfos, a leste",
	[4] = "na praia de areia branca, a leste, ao lado da pedra grande",
	[5] = "na caverna dos rotworms, logo a leste da cidade",
	[6] = "na casinha de madeira na beira do lago, a nordeste",
}

-- texto com a situacao de cada hunt (usado pelo Jai da Boavista)
function folgariaHuntsTexto()
	local abertas, breve = {}, {}
	for i = 1, #FOLGARIA_CAVERNAS do
		local c = FOLGARIA_CAVERNAS[i]
		if c.destino then
			abertas[#abertas + 1] = string.format("%s%s fica %s", c.nome, c.level > 0 and (" (level " .. c.level .. "+)") or "", FOLGARIA_PORTAIS_ONDE[i] or "na cidade")
		else
			breve[#breve + 1] = tostring(i)
		end
	end
	local t = {}
	if #abertas > 0 then
		t[#t + 1] = table.concat(abertas, "; ") .. "."
	end
	if #breve > 0 then
		t[#t + 1] = (#abertas > 0 and "Em breve: portais " or "Por enquanto todas estao chegando: portais ") .. table.concat(breve, ", ") .. "."
	end
	return table.concat(t, " ")
end
