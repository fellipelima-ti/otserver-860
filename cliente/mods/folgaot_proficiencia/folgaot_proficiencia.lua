-- FolgaOt: janela da proficiencia de arma (data/scripts/helblazer/proficiencia.lua, opcode 216)
local OPCODE = 216
local janela, botao = nil, nil
local custoAtual = 0

local function enviar(acao, d)
  local protocolo = g_game.getProtocolGame()
  if protocolo then
    protocolo:sendExtendedOpcode(OPCODE, json.encode({action = acao, data = d or {}}))
  end
end

local function milhar(n)
  local s = tostring(math.floor(tonumber(n) or 0))
  return (s:reverse():gsub('(%d%d%d)', '%1.'):reverse():gsub('^%.', ''))
end

local function status(t, erro)
  if janela then
    janela.rodape.status:setText(t or '')
    janela.rodape.status:setColor(erro and '#ff7a6a' or '#7fd67f')
  end
end

local function desenhar(d)
  if not janela then return end
  janela.niveis:destroyChildren()
  if not d.arma then
    janela.arma:setItemId(0)
    janela.nome:setText('Segure uma arma na mao')
    janela.barra:setPercent(0)
    janela.barra:setText('')
    janela.ajuda:setText('Cada arma (espada, machado, clava, arco, varinha...) ganha a experiencia dos monstros mortos com ela na mao. Equipe uma arma e abra de novo.')
    janela.rodape.trocar:setEnabled(false)
  else
    janela.arma:setItemId(d.arma.item)
    janela.nome:setText(string.format('%s - nivel %d de %d', d.arma.nome, d.nivel, d.max))
    if d.proximo then
      local pct = math.floor((d.exp - d.anterior) * 100 / math.max(1, d.proximo - d.anterior))
      janela.barra:setPercent(pct)
      janela.barra:setText(string.format('%s / %s', milhar(d.exp), milhar(d.proximo)))
    else
      janela.barra:setPercent(100)
      janela.barra:setText(milhar(d.exp) .. ' (nivel maximo)')
    end
    janela.ajuda:setText(string.format('Em cada nivel escolha uma vantagem. Valem com esta arma na mao, contra monstros. Critico: +%d%% de dano.', d.critico or 50))
    local escolhidas = 0
    for i, n in ipairs(d.niveis or {}) do
      local w = g_ui.createWidget('ProfNivel', janela.niveis)
      w.titulo:setText(string.format('Nivel %d', i))
      w.titulo:setTooltip(string.format('Libera com %s de experiencia', milhar(n.meta)))
      if not n.liberado then w.titulo:setColor('#8a7c6c') end
      for o = 1, 2 do
        local b = w['op' .. o]
        b:setText(n.opcoes[o] or '')
        b:setTooltip(n.opcoes[o] or '')
        if n.escolha == o then
          b:setColor('#7fd67f')
          b:setText('> ' .. (n.opcoes[o] or ''))
          b:setEnabled(true)
          b.onClick = function() end
        elseif n.podeEscolher then
          b:setColor('#e8d8c0')
          b:setEnabled(true)
          b.onClick = function() enviar('escolher', {nivel = i, opcao = o}) end
        else
          b:setEnabled(false)
          b:setColor('#8a7c6c')
        end
      end
      if n.escolha > 0 then escolhidas = escolhidas + 1 end
    end
    custoAtual = escolhidas * (d.custoTroca or 0)
    janela.rodape.trocar:setEnabled(escolhidas > 0)
    janela.rodape.trocar:setTooltip(string.format('Zera as escolhas desta arma por %s gold', milhar(custoAtual)))
  end
  local partes = {}
  for _, a in ipairs(d.armas or {}) do
    partes[#partes + 1] = string.format('%s (nivel %d)', a.nome, a.nivel)
  end
  janela.armas:setText(#partes > 0 and ('Suas armas: ' .. table.concat(partes, ', ')) or 'Nenhuma arma com proficiencia ainda.')
end

local function onOpcode(protocol, opcode, buffer)
  local ok, p = pcall(function() return json.decode(buffer) end)
  if not ok or type(p) ~= 'table' then return end
  local d = p.data or {}
  if p.action == 'abrir' then
    if not janela then alternar() end
  elseif p.action == 'estado' then
    desenhar(d)
  elseif p.action == 'msg' then
    status(d.texto, d.erro)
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
  janela = g_ui.displayUI('folgaot_proficiencia')
  janela.rodape.trocar.onClick = function()
    local caixa
    local function sim() enviar('trocar') if caixa then caixa:destroy() caixa = nil end end
    local function nao() if caixa then caixa:destroy() caixa = nil end end
    caixa = displayGeneralBox('Refazer escolhas', string.format('Zerar as escolhas desta arma por %s gold?', milhar(custoAtual)),
      {{text = 'Sim', callback = sim}, {text = 'Nao', callback = nao}, anchor = AnchorHorizontalCenter}, sim, nao)
  end
  janela:show()
  janela:raise()
  janela:focus()
  if botao then botao:setOn(true) end
  enviar('ver')
end

function init()
  ProtocolGame.registerExtendedOpcode(OPCODE, onOpcode)
  connect(g_game, {onGameEnd = fechar})
  if modules.game_mainpanel and modules.game_mainpanel.addToggleButton then
    botao = modules.game_mainpanel.addToggleButton('proficienciaButton', tr('Proficiencia'), '/images/options/button_questlog', alternar, false, 99992)
  end
  g_keyboard.bindKeyDown('Ctrl+Shift+P', alternar)
end

function terminate()
  ProtocolGame.unregisterExtendedOpcode(OPCODE, onOpcode)
  disconnect(g_game, {onGameEnd = fechar})
  g_keyboard.unbindKeyDown('Ctrl+Shift+P')
  fechar()
  if botao then botao:destroy() botao = nil end
end
