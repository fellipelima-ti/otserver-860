-- FolgaOt: janela da forja (data/scripts/helblazer/forja.lua, opcode 208)
local OPCODE = 208
local janela = nil
local dados = nil
local escolha = {el = nil, nivel = 1}
local CORES = {fogo = '#ff7a3a', gelo = '#7ad0ff', terra = '#6fcf5a', energia = '#c08aff', morte = '#b0a0a0', sagrado = '#ffe27a'}

local function enviar(acao, d)
  local protocolo = g_game.getProtocolGame()
  if protocolo then
    protocolo:sendExtendedOpcode(OPCODE, json.encode({action = acao, data = d or {}}))
  end
end

local function avisar() enviar('ola') end

local function formatar(n)
  local s = tostring(math.floor(tonumber(n) or 0))
  local r
  repeat s, r = s:gsub('^(%d+)(%d%d%d)', '%1.%2') until r == 0
  return s
end

local function status(texto, erro)
  if janela then
    janela.rodape.status:setText(texto or '')
    janela.rodape.status:setColor(erro and '#ff7a6a' or '#7fd67f')
  end
end

local function elementoDados(id)
  for _, e in ipairs(dados.elementos or {}) do
    if e.id == id then return e end
  end
end

local function desenhar()
  if not janela or not dados then return end
  local d = dados
  local e = janela.esquerda
  if d.arma then
    e.moldura.arma:setItemId(d.arma.cliente)
    e.nomeArma:setText(d.arma.nome)
  else
    e.moldura.arma:setItemId(0)
    e.nomeArma:setText('Equipe uma arma (mão esquerda ou direita).')
  end
  e.elementos:destroyChildren()
  escolha.el = escolha.el or (d.atual and d.atual.el) or (d.elementos[1] and d.elementos[1].id)
  for _, el in ipairs(d.elementos or {}) do
    local b = g_ui.createWidget('ForjaElemento', e.elementos)
    b:setText(el.nome)
    b:setColor(el.id == escolha.el and (CORES[el.id] or '#ffffff') or '#a89a88')
    b:setOn(el.id == escolha.el)
    b.onClick = function() escolha.el = el.id; desenhar() end
  end
  local r = janela.direita
  r.atual:setText(d.atual and string.format('Atual: %s (resta %s de combate).', d.atual.texto, d.atual.resta) or 'A arma não tem encantamento.')
  r.atual:setColor(d.atual and '#7fd67f' or '#a89a88')
  r.niveis:destroyChildren()
  for i, n in ipairs(d.niveis or {}) do
    local b = g_ui.createWidget('ForjaNivel', r.niveis)
    b:setText(string.format('%s +%d%%', n.nome, n.pct))
    b:setColor(i == escolha.nivel and '#ffd98a' or '#a89a88')
    b:setOn(i == escolha.nivel)
    b.onClick = function() escolha.nivel = i; desenhar() end
  end
  local el = elementoDados(escolha.el) or {}
  local n = d.niveis[escolha.nivel] or {}
  r.explica:setText(string.format('Cada golpe da arma causa %d%% a mais de dano de %s em monstros e jogadores, por 24 horas de combate.', n.pct or 0, (el.nome or ''):lower()))
  r.custos:destroyChildren()
  local ok = (d.gold or 0) >= (n.gold or 0)
  local c1 = g_ui.createWidget('ForjaCusto', r.custos)
  c1.item:setItemId(3031)
  c1.texto:setText(formatar(n.gold) .. ' gold\n(tem ' .. formatar(d.gold) .. ')')
  c1.texto:setColor(ok and '#c8bba8' or '#ff7a6a')
  if (n.gemas or 0) > 0 then
    local c2 = g_ui.createWidget('ForjaCusto', r.custos)
    c2.item:setItemId(el.gemaCliente or 0)
    c2.texto:setText(string.format('%d %s\n(tem %d)', n.gemas, el.gema or '', el.tem or 0))
    local okg = (el.tem or 0) >= n.gemas
    c2.texto:setColor(okg and '#c8bba8' or '#ff7a6a')
    ok = ok and okg
  end
  if (n.foc or 0) > 0 then
    local c3 = g_ui.createWidget('ForjaCusto', r.custos)
    c3.texto:setText(string.format('%d FOC\n(tem %d)', n.foc, d.foc or 0))
    local okf = (d.foc or 0) >= n.foc
    c3.texto:setColor(okf and '#c8bba8' or '#ff7a6a')
    ok = ok and okf
  end
  r.encantar:setEnabled(ok and d.arma ~= nil and d.perto)
  if not d.perto then status('Chegue perto da forja (cidade VIP) para encantar.', true) end
end

local function onOpcode(protocol, opcode, buffer)
  local ok, p = pcall(function() return json.decode(buffer) end)
  if not ok or type(p) ~= 'table' then return end
  local d = p.data or {}
  if p.action == 'abrir' then
    if not janela then
      janela = g_ui.displayUI('folgaot_forja')
      janela.direita.encantar.onClick = function()
        enviar('encantar', {el = escolha.el, nivel = escolha.nivel})
      end
    end
    janela:show()
    janela:raise()
    janela:focus()
    status('')
    dados = d
    desenhar()
  elseif not janela then
    return
  elseif p.action == 'estado' then
    dados = d
    desenhar()
  elseif p.action == 'msg' then
    status(d.texto, d.erro)
  end
end

function fechar()
  if janela then
    janela:destroy()
    janela = nil
  end
end

function init()
  ProtocolGame.registerExtendedOpcode(OPCODE, onOpcode)
  connect(g_game, {onGameStart = avisar, onGameEnd = fechar})
  if g_game.isOnline() then avisar() end
end

function terminate()
  ProtocolGame.unregisterExtendedOpcode(OPCODE, onOpcode)
  disconnect(g_game, {onGameStart = avisar, onGameEnd = fechar})
  fechar()
end
