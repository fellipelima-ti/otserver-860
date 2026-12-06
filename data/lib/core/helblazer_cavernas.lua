--[[
	FolgaOt - as hunts VIP (portais espalhados em volta de Rhyves; a descricao de cada portal diz para qual hunt ele leva)
	Para abrir uma hunt: ponha o destino (Position) e, se quiser, o nome e o level minimo.
	Enquanto o destino for nil, o portal avisa "em breve". 
	Portais: action id 47901 a 47906 (tools/criar_folgaria.py). Script: data/scripts/helblazer/cavernas.lua
]]

FOLGARIA_CAVERNAS = {
	[1]  = {nome = "Cave das Almas", level = 300, destino = Position(1355, 1156, 8)},
	[2]  = {nome = "Cave das Medusas", level = 200, destino = Position(1612, 1155, 8)},
	[3]  = {nome = "Boquinhas da Felicidade", level = 350, destino = Position(1884, 1176, 8)},
	[4]  = {nome = "Vem pra Melhor", level = 400, destino = Position(2136, 1170, 8)},
	[5]  = {nome = "Sou de Isave", level = 450, destino = Position(2409, 1185, 8)},
	[6]  = {nome = "Vem ser Feliz", level = 200, destino = Position(2602, 1199, 8)},
	[7]  = {nome = "Ninho das Cobras", level = 500, destino = Position(1385, 1483, 8)},
	[8]  = {nome = "Fortaleza dos Falcoes", level = 550, destino = Position(1595, 1484, 8)},
	[9]  = {nome = "Templo das Asuras", level = 600, destino = Position(1820, 1481, 8)},
	[10] = {nome = "Forja do Ferumbras", level = 800, destino = Position(2047, 1480, 8)},
	[11] = {nome = "Guerra das Almas", level = 1000, destino = Position(2290, 1489, 8)},
	-- portal criado pelo servidor (data/scripts/helblazer/hazard.lua)
	[12] = {nome = "Jardins Primais (Hazard)", level = 300, destino = Position(33517, 32858, 14)},
}

-- posicao do portal de cada hunt (tools/vip_rhyves.py)
FOLGARIA_PORTAIS_POS = {
	[1] = Position(204, 517, 7), -- bueiro (data/scripts/helblazer/cavernas.lua, FOLGARIA_BUEIROS)
	[2] = Position(108, 448, 7), -- tumulo (FOLGARIA_BUEIROS)
	[3] = Position(302, 449, 7), -- escada (FOLGARIA_BUEIROS)
	[4] = Position(156, 336, 6), -- portal no barco (FOLGARIA_BUEIROS)
	[5] = Position(149, 557, 7), -- escada (FOLGARIA_BUEIROS)
	[6] = Position(156, 338, 6), -- portal no barco (FOLGARIA_BUEIROS)
	[7] = Position(280, 478, 7), -- bau (FOLGARIA_BUEIROS)
	[8] = Position(162, 336, 6), -- portal no barco (FOLGARIA_BUEIROS)
	[9] = Position(162, 338, 6), -- portal no barco (FOLGARIA_BUEIROS)
	[10] = Position(123, 317, 7), -- trono (FOLGARIA_BUEIROS)
	[11] = Position(116, 539, 7), -- escada (FOLGARIA_BUEIROS)
	[12] = Position(102, 497, 7), -- bueiro (FOLGARIA_BUEIROS)
}

-- hunts que se entra por um bueiro (sewer grate), uma escada (tipo = "escada") ou um tumulo (tipo = "tumulo") ou
-- um bau (tipo = "bau"), um trono (tipo = "trono") ou um portal noutro lugar (tipo = "portal").
-- portalAntigo: portal que existia antes no mapa (o servidor tira ao ligar); volta: onde o portal de volta da hunt deixa;
-- placa: placa (street sign) que indica o bueiro; direcao: de onde a placa esta, para que lado fica o bueiro
FOLGARIA_BUEIROS = {
	[1] = {pos = Position(204, 517, 7), portalAntigo = Position(115, 476, 11), volta = Position(205, 517, 7),
		placa = Position(210, 509, 7), direcao = "logo a sudoeste daqui"},
	[5] = {tipo = "escada", pos = Position(149, 557, 7), portalAntigo = Position(213, 387, 9), volta = Position(150, 557, 7),
		placa = Position(148, 556, 7), direcao = "ao lado desta placa"},
	[11] = {tipo = "escada", pos = Position(116, 539, 7), portalAntigo = Position(166, 413, 7), volta = Position(117, 539, 7),
		placa = Position(118, 537, 7), direcao = "logo a sudoeste desta placa"},
	-- escada no lugar do portal (escadaDesce/escadaSobe: ids das escadas; sem eles usa as de pedra)
	[3] = {tipo = "escada", pos = Position(302, 449, 7), portalAntigo = Position(302, 449, 7), volta = Position(303, 449, 7),
		escadaDesce = 432, escadaSobe = 1385},
	-- bau: o bau que ja esta no mapa (large trunk 1753); clicar leva para a hunt. A saida e um bau igual no lugar do
	-- portal de volta (perto de onde o jogador cai); clicar nele volta
	[7] = {tipo = "bau", item = 1753, pos = Position(280, 478, 7), portalAntigo = Position(177, 375, 7),
		volta = Position(279, 478, 7)},
	-- trono: o trono grande (2 pisos, item 5915) da sala ao noroeste; clicar leva para a hunt. A saida continua sendo o
	-- portal de dentro da hunt, que passa a levar para a frente do trono (voltaPortal)
	[10] = {tipo = "trono", item = 5915, pos = Position(123, 317, 7), pos2 = Position(122, 317, 7),
		portalAntigo = Position(169, 364, 7), volta = Position(123, 318, 7), voltaPortal = true},
	-- portais no barco da direita, ao norte de Rhyves (andar 6): cada um com a sua placa; a volta e o portal de dentro
	-- da hunt, que passa a levar para o lado do portal no barco
	[4] = {tipo = "portal", pos = Position(156, 336, 6), portalAntigo = Position(279, 416, 7), volta = Position(157, 336, 6),
		voltaPortal = true, placa = Position(155, 336, 6), direcao = "ao lado desta placa"},
	[6] = {tipo = "portal", pos = Position(156, 338, 6), portalAntigo = Position(307, 338, 7), volta = Position(157, 338, 6),
		voltaPortal = true, placa = Position(155, 338, 6), direcao = "ao lado desta placa"},
	[8] = {tipo = "portal", pos = Position(162, 336, 6), portalAntigo = Position(181, 381, 7), volta = Position(161, 336, 6),
		voltaPortal = true, placa = Position(163, 336, 6), direcao = "ao lado desta placa"},
	[9] = {tipo = "portal", pos = Position(162, 338, 6), portalAntigo = Position(193, 391, 7), volta = Position(161, 338, 6),
		voltaPortal = true, placa = Position(163, 338, 6), direcao = "ao lado desta placa"},
	-- tumulo: o tumulo que ja existe no cemiterio (item 1406); clicar nele leva para a hunt (pisar nao)
	[2] = {tipo = "tumulo", item = 1406, pos = Position(108, 448, 7), portalAntigo = Position(170, 481, 5),
		volta = Position(108, 449, 7), placa = Position(109, 447, 7), direcao = "logo a sudoeste desta placa"},
	-- Hazard: o portal e a volta eram criados por data/scripts/helblazer/hazard.lua; com o bueiro, o hazard.lua poe o
	-- rope spot no lugar do portal de volta (voltaManual: cavernas.lua nao procura portal perto da chegada)
	[12] = {pos = Position(102, 497, 7), volta = Position(103, 497, 7), voltaManual = true,
		placa = Position(103, 496, 7), direcao = "logo a sudoeste desta placa"},
}

-- portais que saem do mapa ao ligar (os dois do barco da direita, ao norte de Rhyves, deram lugar aos portais das hunts)
FOLGARIA_REMOVER_PORTAIS = {Position(159, 335, 6), Position(159, 340, 6),
	-- portais do mapa antigo na regiao VIP sem destino (ou com destino que nao existe): nao levavam a lugar nenhum
	Position(122, 86, 10), Position(304, 74, 3), Position(136, 553, 3), Position(182, 669, 13), Position(455, 446, 8)}

-- saidas por corda/exani tera: num piso marcado (rope spot), usar corda ou exani tera leva para "destino"
-- (preenchido ao ligar por data/scripts/helblazer/cavernas.lua; usado em magic_rope.lua e onUseRope)
FOLGARIA_SAIDAS_CORDA = FOLGARIA_SAIDAS_CORDA or {}

function folgaotSaidaCorda(pos)
	return pos and FOLGARIA_SAIDAS_CORDA[pos.x .. "," .. pos.y .. "," .. pos.z]
end

-- onde fica o portal de cada hunt (tools/vip_rhyves.py, PORTAIS)
FOLGARIA_PORTAIS_ONDE = {
	[1] = "no bueiro ao sul de Rhyves (204, 517)",
	[2] = "no tumulo do cemiterio a oeste de Rhyves (108, 448): clique nele",
	[3] = "na escada da casinha de madeira da ilha dos elfos, a leste",
	[4] = "no barco da direita, ao norte de Rhyves (conves de cima)",
	[5] = "na escada de pedra ao sul de Rhyves (149, 557)",
	[6] = "no barco da direita, ao norte de Rhyves (conves de cima)",
	[7] = "no bau grande da cabana a sudeste de Rhyves (280, 478): clique nele",
	[8] = "no barco da direita, ao norte de Rhyves (conves de cima)",
	[9] = "no barco da direita, ao norte de Rhyves (conves de cima)",
	[10] = "no trono da sala real a noroeste de Rhyves (123, 317): clique nele",
	[11] = "na escada de pedra ao sudoeste de Rhyves (116, 539)",
	[12] = "no bueiro a sudoeste de Rhyves (102, 497)",
}

-- texto com a situacao de cada hunt 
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
