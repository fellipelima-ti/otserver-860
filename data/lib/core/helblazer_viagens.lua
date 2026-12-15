--[[
	FolgaOt - viagens de barco (NPC "Marinheiro Folga")
	Em cada porto (e no templo das nossas 5 cidades) fica um Marinheiro Folga que leva a
	qualquer cidade da lista. As posicoes de "barqueiro" sao onde o NPC fica (o spawn dele esta em
	tools/spawns_extras.xml); "chegada" e onde o jogador aparece no destino.
	A cidade VIP (Rhyves) nao fica aqui: so se entra nela pelo Marinheiro VIP (barco VIP do porto de Thais).
	vip = true numa linha: cidade VIP. Ela sai da lista do Marinheiro Folga; so se vai la pelo Marinheiro VIP.
	Para tirar uma cidade da lista, apague a linha. Para cobrar outro valor, mude o preco.
]]

HELBLAZER_VIAGEM_PRECO = 100 -- gold por viagem (mochila ou banco); 0 = de graca

HELBLAZER_VIAGENS = {
	{nome = "Thais", chegada = Position(32310, 32210, 6), barqueiro = Position(32309, 32210, 6)},
	{nome = "Venore", chegada = Position(32954, 32022, 6), barqueiro = Position(32954, 32021, 6)},
	{nome = "Carlin", chegada = Position(32387, 31820, 6), barqueiro = Position(32387, 31819, 6)},
	{nome = "Ab\'Dendriel", chegada = Position(32734, 31668, 6), barqueiro = Position(32734, 31669, 6)},
	{nome = "Edron", chegada = Position(33173, 31764, 6), barqueiro = Position(33174, 31764, 6)},
	{nome = "Kazordoon", chegada = Position(32659, 31957, 15), barqueiro = Position(32658, 31957, 15)},
	{nome = "Darashia", chegada = Position(33289, 32480, 6), barqueiro = Position(33289, 32481, 6)},
	{nome = "Ankrahmun", chegada = Position(33092, 32883, 6), barqueiro = Position(33092, 32882, 6)},
	{nome = "Port Hope", chegada = Position(32527, 32784, 6), barqueiro = Position(32528, 32784, 6)},
	{nome = "Liberty Bay", chegada = Position(32285, 32892, 6), barqueiro = Position(32284, 32892, 6)},
	{nome = "Svargrond", chegada = Position(32341, 31108, 6), barqueiro = Position(32340, 31108, 6)},
	{nome = "Yalahar", chegada = Position(32816, 31272, 6), barqueiro = Position(32805, 31271, 6)},
	{nome = "Gengia", chegada = Position(31272, 31178, 6), barqueiro = Position(31270, 31180, 6)},
	{nome = "Rathleton", chegada = Position(33640, 31957, 6), barqueiro = Position(33641, 31957, 6)},
	{nome = "Krailos", chegada = Position(33492, 31710, 6), barqueiro = Position(33491, 31710, 6)},
	{nome = "Issavi", chegada = Position(33902, 31463, 6), barqueiro = Position(33902, 31462, 6)},
	{nome = "Roshamuul", chegada = Position(33494, 32567, 7), barqueiro = Position(33494, 32568, 7)},
	{nome = "Gray Beach", chegada = Position(33445, 31321, 9), barqueiro = Position(33444, 31321, 9)},
	{nome = "Bounac", chegada = Position(32427, 32445, 7), barqueiro = Position(32426, 32445, 7)},
	{nome = "Cobra Bastion", chegada = Position(33398, 32653, 7), barqueiro = Position(33397, 32653, 7)},
	{nome = "Farmine", chegada = Position(33020, 31520, 11), barqueiro = Position(33019, 31520, 11)},
	{nome = "Gnomprona", chegada = Position(33518, 32854, 14), barqueiro = Position(33517, 32854, 14)},
	{nome = "Feyrist", chegada = Position(33491, 32223, 7), barqueiro = Position(33490, 32223, 7)},
	{nome = "Oken", chegada = Position(32014, 30340, 6), barqueiro = Position(32013, 30341, 6)},
	{nome = "Candia", chegada = Position(33338, 32124, 7), barqueiro = Position(33339, 32125, 7)},
	{nome = "Marapur", chegada = Position(33842, 32854, 7), barqueiro = Position(33843, 32853, 7)},
	{nome = "Silvertides", chegada = Position(33776, 32843, 7), barqueiro = Position(33777, 32842, 7)},
	{nome = "Moonfall", chegada = Position(33797, 32756, 5), barqueiro = Position(33798, 32755, 5)},
	{nome = "Trekolt", chegada = Position(95, 117, 7), barqueiro = Position(94, 117, 7)},
	{nome = "Varak", chegada = Position(242, 429, 12), barqueiro = Position(241, 429, 12)},
	{nome = "Jorvik", chegada = Position(496, 172, 7), barqueiro = Position(495, 172, 7)},
	{nome = "Saund", chegada = Position(240, 566, 7), barqueiro = Position(239, 566, 7)},
}

-- Cidade da lista cujo nome aparece na mensagem (aceita "ab dendriel", "abdendriel", "port hope"...)
function helblazerViagemPorNome(msg)
	local limpa = msg:lower():gsub("[^a-z]", "")
	for _, v in ipairs(HELBLAZER_VIAGENS) do
		local nome = v.nome:lower():gsub("[^a-z]", "")
		if not v.vip and limpa:find(nome, 1, true) then
			return v
		end
	end
	return nil
end

function helblazerViagensTexto()
	local nomes = {}
	for _, v in ipairs(HELBLAZER_VIAGENS) do
		if not v.vip then
			nomes[#nomes + 1] = "{" .. v.nome .. "}"
		end
	end
	return table.concat(nomes, ", ")
end
