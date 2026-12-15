-- FolgaOt: Cyclopedia de personagem (data/scripts/helblazer/cyclopedia.lua, opcode 215)
-- Abas: Personagem, Conquistas (todas, com filtro e busca), Mortes e Recordes. Atalho: Ctrl+Shift+C.
local OPCODE = 215
local janela, botao = nil, nil
local aba = 'personagem'
local conquistas, partes = {}, {}
local FILTROS = {'Todas', 'Obtidas', 'Faltam', 'Do FolgaOt'}

local function enviar(acao, d)
  local protocolo = g_game.getProtocolGame()
  if protocolo then
    protocolo:sendExtendedOpcode(OPCODE, json.encode({action = acao, data = d or {}}))
  end
end

local function status(t)
  if janela then janela.rodape.status:setText(t or '') end
end

local function limpar()
  janela.conteudo:destroyChildren()
  janela.conteudoBarra:setValue(0)
end

local function linha(nome, valor)
  local w = g_ui.createWidget('CycLinha', janela.conteudo)
  w.nome:setText(nome)
  w.valor:setText(tostring(valor))
  return w
end

local function titulo(t)
  local l = g_ui.createWidget('CycTexto', janela.conteudo)
  l:setText(t)
  l:setColor('#e0aa48')
  l:setMarginTop(6)
end

local function milhar(n)
  local s = tostring(math.floor(tonumber(n) or 0))
  local r = s:reverse():gsub('(%d%d%d)', '%1.'):reverse()
  return (r:gsub('^%.', ''))
end

local function desenharPersonagem(d)
  limpar()
  titulo(string.format('%s - level %d %s', d.nome, d.level, d.voc))
  linha('Experiencia', string.format('%s (%d%% para o level %d)', milhar(d.exp), d.pct, d.level + 1))
  linha('Magic level', d.ml)
  linha('Vida', string.format('%s / %s', milhar(d.vida[1]), milhar(d.vida[2])))
  linha('Mana', string.format('%s / %s', milhar(d.mana[1]), milhar(d.mana[2])))
  linha('Capacidade livre', milhar(d.cap) .. ' oz')
  linha('Velocidade', d.vel)
  linha('Stamina', string.format('%d:%02d', math.floor(d.stamina / 60), d.stamina % 60))
  linha('Soul', d.soul)
  linha('Banco', milhar(d.banco) .. ' gold')
  if d.cidade ~= '' then linha('Cidade', d.cidade) end
  if d.guild ~= '' then linha('Guild', d.guild) end
  linha('VIP', (d.vip or 0) > 0 and (d.vip .. ' dia(s)') or 'nao')
  linha('Prey wildcards', d.coringas or 0)
  if d.online then linha('Tempo de jogo', string.format('%d h %02d min', math.floor(d.online / 3600), math.floor(d.online % 3600 / 60))) end
  if d.criado and d.criado > 0 then linha('Criado em', os.date('%d/%m/%Y', d.criado)) end
  if d.conquistas then linha('Conquistas', string.format('%d de %d (%d pontos)', d.conquistas[1], d.conquistas[2], d.conquistas[3])) end
  titulo('Skills')
  for _, s in ipairs(d.skills or {}) do
    linha(s[1], string.format('%d  (%d%%)', s[2], s[3]))
  end
  status('')
end

local function desenharRecordes(d)
  limpar()
  titulo('Recordes')
  for _, r in ipairs(d) do
    local w = linha(r[1], r[2])
    w.valor:setTooltip(r[2])
  end
  status('')
end

local function desenharMortes(d)
  limpar()
  titulo('Ultimas mortes')
  if #d == 0 then
    local l = g_ui.createWidget('CycTexto', janela.conteudo)
    l:setText('Nenhuma morte. Continue assim!')
  end
  for _, m in ipairs(d) do
    local l = g_ui.createWidget('CycTexto', janela.conteudo)
    local por = m[3]
    if m[5] ~= '' and m[5] ~= m[3] then por = por .. ' e ' .. m[5] end
    l:setText(string.format('%s - morreu no level %d para %s', m[1], m[2], por))
    l:setColor(m[4] and '#ff7a6a' or '#e8d8c0')
  end
  status('')
end

local function desenharConquistas()
  if not janela or aba ~= 'conquistas' then return end
  limpar()
  local filtro = janela.filtros.tipo:getCurrentOption() and janela.filtros.tipo:getCurrentOption().text or 'Todas'
  local q = janela.filtros.busca:getText():lower()
  local tem, pontos, mostradas = 0, 0, 0
  for _, c in ipairs(conquistas) do
    if c[6] == 1 then tem = tem + 1; pontos = pontos + c[4] end
  end
  for _, c in ipairs(conquistas) do
    local ok = (filtro == 'Todas') or (filtro == 'Obtidas' and c[6] == 1) or (filtro == 'Faltam' and c[6] == 0) or (filtro == 'Do FolgaOt' and c[7] == 1)
    if ok and q ~= '' then
      ok = c[2]:lower():find(q, 1, true) or c[5]:lower():find(q, 1, true)
    end
    if ok and mostradas < 400 then
      mostradas = mostradas + 1
      local w = g_ui.createWidget('CycConquista', janela.conteudo)
      w.nome:setText((c[6] == 1 and '' or '') .. c[2] .. (c[7] == 1 and '  [FolgaOt]' or ''))
      w.nome:setColor(c[6] == 1 and '#e0aa48' or '#8a7c6c')
      w.pontos:setText(string.rep('*', c[3]) .. '  ' .. c[4] .. ' pt' .. (c[6] == 1 and '  OK' or ''))
      w.pontos:setColor(c[6] == 1 and '#7fd67f' or '#8a7c6c')
      w.desc:setText(c[5])
      w.desc:setTooltip(c[5])
      w:setOpacity(c[6] == 1 and 1 or 0.75)
    end
  end
  status(string.format('%d de %d conquistas, %d pontos. Mostrando %d.', tem, #conquistas, pontos, mostradas))
end

local function trocarAba(nova)
  if not janela then return end
  aba = nova
  for _, a in ipairs({'personagem', 'conquistas', 'mortes', 'recordes'}) do
    janela.abas[a]:setOn(a == nova)
    janela.abas[a]:setColor(a == nova and '#e0aa48' or '#c8b8a0')
  end
  janela.filtros:setVisible(nova == 'conquistas')
  janela.filtros:setHeight(nova == 'conquistas' and 22 or 0)
  limpar()
  status('Carregando...')
  if nova == 'conquistas' then
    conquistas, partes = {}, {}
  end
  enviar(nova)
end

-- ------------------------------------------------------------------ ponte para a Cyclopedia oficial (aba Character)
-- A Cyclopedia do OTClient pede os dados do personagem com requestCharacterInfo, que o servidor 8.60 nao entende.
-- Aqui os pedidos que o FolgaOt sabe responder viram cy_char deste opcode; os outros (combate do 14.10, itens,
-- roupas, store) ficam sem resposta e a subaba fica vazia.
local originalCharInfo = nil

local function pedirCharInfo(id, tipo, quantos, pagina)
  local T = CyclopediaCharacterInfoTypes or {}
  if tipo == T.GeneralStats then enviar('cy_char', {t = 'geral'})
  elseif tipo == T.RecentDeaths then enviar('cy_char', {t = 'mortes'})
  elseif tipo == T.RecentPVPKills then enviar('cy_char', {t = 'kills'})
  elseif tipo == T.Badges then enviar('cy_char', {t = 'badges'})
  elseif tipo == T.CombatStats then enviar('cy_char', {t = 'combate'})
  elseif tipo == T.StoreSummary then enviar('cy_char', {t = 'store'})
  elseif tipo == T.ItemSummary then enviar('cy_char', {t = 'itens'})
  elseif tipo == T.OutfitsAndMounts then enviar('cy_char', {t = 'aparencias'})
  end
end

-- ------------------------------------------------------------------ aba Houses
-- A aba Houses le os dados de cada casa numa tabela HOUSE que o cliente nao traz: ela e montada aqui com as casas
-- do nosso servidor. Lances e transferencias ficam no site (pagina Casas).
local function cyc() return modules.game_cyclopedia end

local function pedirCasas(cidade)
  enviar('cy_char', {t = 'casas', cidade = cidade or ''})
end

local function mostrarCasas(d)
  local cy = cyc()
  if not cy or not cy.Cyclopedia or not cy.Cyclopedia.loadHouseList then return end
  cy.HOUSE = cy.HOUSE or {}
  local dados, outros = {}, {}
  for i, x in ipairs(d.casas or {}) do
    local c = {id = x[1], nome = x[2], aluguel = x[3], sqm = x[4], camas = x[5], dono = x[6], pago = x[7], lance = x[8], fim = x[9], quem = x[10]}
    cy.HOUSE[c.id] = {name = c.nome, description = '', rent = c.aluguel, beds = c.camas, sqm = c.sqm, GH = 0, shop = 0}
    local alugada = c.dono ~= ''
    dados[i - 1] = {houseId = c.id, state = alugada and 2 or 0, paidUntil = c.pago,
      bidEnd = (not alugada and c.fim > 0) and c.fim or nil, hightestBid = (not alugada and c.lance > 0) and c.lance or nil}
    outros[i - 1] = {owner = alugada and c.dono or nil, bidName = c.quem ~= '' and c.quem or nil}
  end
  pcall(cy.Cyclopedia.loadHouseList, dados, outros)
end

local function avisoSite()
  displayInfoBox(tr('Casas'), tr('Lances, mudancas e transferencias de casa sao feitos no site do FolgaOt (pagina Casas) ou com os comandos de casa no jogo.'))
end

local casasLigadas = false
local function ligarCasas()
  local cy = cyc()
  if casasLigadas or not cy or not cy.Cyclopedia then return end
  casasLigadas = true
  -- a aba chama selectTown ao abrir (Own Houses) e ao trocar de cidade
  local cidadeOriginal = cy.Cyclopedia.selectTown
  cy.Cyclopedia.selectTown = function(widget, text, tipo)
    if cidadeOriginal then cidadeOriginal(widget, text, tipo) end
    pedirCasas((tipo ~= 0 and text) or '')
  end
  for _, nome in ipairs({'requestBidHouse', 'requestTransferHouse', 'requestMoveOutHouse', 'requestCancelHouseTransfer',
      'requestAcceptHouseTransfer', 'requestRejectHouseTransfer'}) do
    g_game[nome] = avisoSite
  end
  g_game.requestShowHouses = function(cidade) pedirCasas(cidade) end
end

local function ponte(acao, d)
  if acao == 'cy_geral' then signalcall(g_game.onParseCyclopediaCharacterGeneralStats, d, d.skills or {})
  elseif acao == 'cy_mortes' then signalcall(g_game.onCyclopediaCharacterRecentDeaths, d)
  elseif acao == 'cy_kills' then signalcall(g_game.onCyclopediaCharacterRecentKills, d)
  elseif acao == 'cy_badges' then
    signalcall(g_game.onParseCyclopediaCharacterBadges, 1, 1, d.vip == true and 1 or 0, d.titulo or '', {})
  elseif acao == 'cy_itens' then
    local function lista(l)
      local r = {}
      for _, x in ipairs(l or {}) do r[#r + 1] = {itemId = x[1], amount = x[2]} end
      return r
    end
    signalcall(g_game.onUpdateCyclopediaCharacterItemSummary, {inventory = lista(d.inventory), depot = lista(d.depot),
      store = {}, stash = {}, inbox = {}})
  elseif acao == 'cy_aparencias' then
    local c = d.cor or {}
    local cor = {lookHead = c[1] or 0, lookBody = c[2] or 0, lookLegs = c[3] or 0, lookFeet = c[4] or 0}
    local roupas, montarias = {}, {}
    for i, r in ipairs(d.roupas or {}) do roupas[i] = {lookType = r[1], name = r[2], addons = r[3]} end
    for i, m in ipairs(d.montarias or {}) do montarias[i] = {mountId = m[1], name = m[2]} end
    signalcall(g_game.onParseCyclopediaCharacterAppearances, cor, roupas, montarias, {})
  elseif acao == 'cy_casas' then mostrarCasas(d)
  elseif acao == 'cy_store' then
    local compras = {}
    for i, c in ipairs(d.compras or {}) do compras[i] = {i, c[1], tostring(c[2]) .. ' coins'} end
    signalcall(g_game.onParseCyclopediaStoreSummary, d.xp or 0, 0, d.bencaos or {}, d.preyPermanente or 0, d.coringas or 0,
      false, 0, false, d.hirelings or 0, {}, compras)
  elseif acao == 'cy_combate' then
    local dados = {weaponElement = d.danoElemento > 0 and d.tipoElemento or 0, weaponMaxHitChance = d.ataque or 0,
      weaponElementDamage = d.danoElemento or 0, weaponElementType = d.tipoElemento or 0,
      defense = d.defesa or 0, armor = d.armadura or 0, haveBlessings = d.bencaos or 0}
    local extras = {{0, (d.critico or 0) * 100}, {1, (d.danoCritico or 0) * 100}, {2, (d.vida or 0) * 100}, {3, (d.mana or 0) * 100}}
    -- protecao por elemento: positivo = valor * 100; negativo = 65535 - |valor| * 100 (como no protocolo do Tibia)
    local protecoes = {}
    for _, p in ipairs(d.protecoes or {}) do
      local v = p[2] >= 0 and p[2] * 100 or 65535 + p[2] * 100
      protecoes[#protecoes + 1] = {p[1], v}
    end
    signalcall(g_game.onParseCyclopediaCharacterCombatStats, dados, 0, extras, {}, {}, protecoes, {})
  end
end

local function onOpcode(protocol, opcode, buffer)
  local ok, p = pcall(function() return json.decode(buffer) end)
  if not ok or type(p) ~= 'table' then return end
  local d = p.data or {}
  if type(p.action) == 'string' and p.action:sub(1, 3) == 'cy_' then
    ponte(p.action, d)
    return
  end
  if p.action == 'abrir' then
    if not janela then alternar() end
    return
  end
  if not janela then return end
  if p.action == 'personagem' and aba == 'personagem' then desenharPersonagem(d)
  elseif p.action == 'recordes' and aba == 'recordes' then desenharRecordes(d)
  elseif p.action == 'mortes' and aba == 'mortes' then desenharMortes(d)
  elseif p.action == 'conquistas' and aba == 'conquistas' then
    partes[d.parte] = d.itens or {}
    local completo = true
    for i = 1, d.total or 1 do
      if not partes[i] then completo = false break end
    end
    if completo then
      conquistas = {}
      for i = 1, d.total do
        for _, c in ipairs(partes[i]) do conquistas[#conquistas + 1] = c end
      end
      desenharConquistas()
    else
      status(string.format('Carregando conquistas... (%d de %d)', d.parte, d.total))
    end
  end
end

function fechar()
  if janela then
    janela:destroy()
    janela = nil
  end
  if botao then botao:setOn(false) end
end

function alternar()
  if janela then fechar() return end
  if not g_game.isOnline() then return end
  janela = g_ui.displayUI('folgaot_cyclopedia')
  for _, a in ipairs({'personagem', 'conquistas', 'mortes', 'recordes'}) do
    janela.abas[a].onClick = function() trocarAba(a) end
  end
  for _, f in ipairs(FILTROS) do
    janela.filtros.tipo:addOption(f)
  end
  janela.filtros.tipo.onOptionChange = function() desenharConquistas() end
  janela.filtros.busca.onTextChange = function() desenharConquistas() end
  janela:show()
  janela:raise()
  janela:focus()
  if botao then botao:setOn(true) end
  trocarAba('personagem')
end

function init()
  ProtocolGame.registerExtendedOpcode(OPCODE, onOpcode)
  originalCharInfo = g_game.requestCharacterInfo
  g_game.requestCharacterInfo = pedirCharInfo
  connect(g_game, {onGameStart = ligarCasas})
  if g_game.isOnline() then ligarCasas() end
  connect(g_game, {onGameEnd = fechar})
  if modules.game_mainpanel and modules.game_mainpanel.addToggleButton then
    botao = modules.game_mainpanel.addToggleButton('cyclopediaFolgaButton', tr('Conquistas e recordes (FolgaOt)'), '/images/options/button_questlog', alternar, false, 99993)
  end
  g_keyboard.bindKeyDown('Ctrl+Shift+C', alternar)
end

function terminate()
  ProtocolGame.unregisterExtendedOpcode(OPCODE, onOpcode)
  if originalCharInfo then g_game.requestCharacterInfo = originalCharInfo end
  disconnect(g_game, {onGameEnd = fechar})
  g_keyboard.unbindKeyDown('Ctrl+Shift+C')
  fechar()
  if botao then botao:destroy() botao = nil end
end
