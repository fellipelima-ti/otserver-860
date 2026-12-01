--[[
	FolgaOt - as 12 hunts da Folgaria (portais na casa do Jai da Boavista, do 1 a esquerda ao 12 a direita)
	Para abrir uma hunt: ponha o destino (Position) e, se quiser, o nome e o level minimo.
	Enquanto o destino for nil, o portal avisa "em breve". O Jai da Boavista le esta lista.
	Portais: action id 47901 a 47912 (tools/criar_folgaria.py). Script: data/scripts/helblazer/cavernas.lua
]]

FOLGARIA_CAVERNAS = {
	[1]  = {nome = "Cave das Almas", level = 300, destino = Position(1355, 1156, 8)},
	[2]  = {nome = "Cave das Medusas", level = 200, destino = Position(1612, 1155, 8)},
	[3]  = {nome = "Boquinhas da Felicidade", level = 350, destino = Position(1884, 1176, 8)},
	[4]  = {nome = "Vem pra Melhor", level = 400, destino = Position(2136, 1170, 8)},
	[5]  = {nome = "Sou de Isave", level = 450, destino = Position(2409, 1185, 8)},
	[6]  = {nome = "Vem ser Feliz", level = 200, destino = Position(2602, 1199, 8)},
	[7]  = {nome = "Hunt 7",  level = 0, destino = nil},
	[8]  = {nome = "Hunt 8",  level = 0, destino = nil},
	[9]  = {nome = "Hunt 9",  level = 0, destino = nil},
	[10] = {nome = "Hunt 10", level = 0, destino = nil},
	[11] = {nome = "Hunt 11", level = 0, destino = nil},
	[12] = {nome = "Hunt 12", level = 0, destino = nil},
}

-- texto com a situacao de cada hunt (usado pelo Jai da Boavista)
function folgariaHuntsTexto()
	local abertas, breve = {}, {}
	for i = 1, 12 do
		local c = FOLGARIA_CAVERNAS[i]
		if c.destino then
			abertas[#abertas + 1] = string.format("portal %d: %s%s", i, c.nome, c.level > 0 and (" (level " .. c.level .. "+)") or "")
		else
			breve[#breve + 1] = tostring(i)
		end
	end
	local t = {}
	if #abertas > 0 then
		t[#t + 1] = "Abertas: " .. table.concat(abertas, "; ") .. "."
	end
	if #breve > 0 then
		t[#t + 1] = (#abertas > 0 and "Em breve: portais " or "Por enquanto todas estao chegando: portais ") .. table.concat(breve, ", ") .. "."
	end
	return table.concat(t, " ")
end
