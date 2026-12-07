-- FolgaOt: janela do Prey (data/scripts/helblazer/prey.lua, opcode 206)
local OPCODE = 206
local janela, botao = nil, nil
local ICONE = {dano = 'prey_bigdamage', defesa = 'prey_bigdefense', xp = 'prey_bigxp', loot = 'prey_bigloot'}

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

local function tempo(seg)
  seg = math.max(0, tonumber(seg) or 0)
  return string.format('%dh%02d', math.floor(seg / 3600), math.floor(seg % 3600 / 60))
end

function fechar()
  if janela then
    janela:destroy()
    janela = nil
  end
  if botao then botao:setOn(false) end
end

local function desenhar(d)
  if not janela then return end
  janela.colunas:destroyChildren()
  janela.coringas:setText(string.format('Coringas: %d', d.coringas or 0))
  for slot, s in ipairs(d.slots or {}) do
    local c = g_ui.createWidget('PreyColuna', janela.colunas)
    c.titulo:setText('Prey ' .. slot)
    if not s.liberado then
      c.ativo:setVisible(false)
      c.escolha:setVisible(false)
      c.bloqueado:setVisible(true)
    elseif s.ativo then
      c.ativo:setVisible(true)
      c.escolha:setVisible(false)
      local lk = s.look or {}
      if (lk[1] or 0) > 0 then
        c.ativo.criatura:setOutfit({type = lk[1], head = lk[2], body = lk[3], legs = lk[4], feet = lk[5], addons = lk[6]})
      end
      c.ativo.monstro:setText(s.monstro)
      c.ativo.icone:setImageSource('/images/game/prey/' .. (ICONE[s.bonus] or 'prey_bignobonus'))
      c.ativo.bonus:setText(string.format('%s +%d%%', s.nomeBonus, s.valor))
      for i = 1, 10 do
        local e = g_ui.createWidget('UIWidget', c.ativo.estrelas)
        e:setSize({width = 12, height = 12})
        e:setImageSource('/images/game/prey/' .. (i <= s.estrelas and 'prey_star' or 'prey_nostar'))
      end
      c.ativo.resta:setText('Resta ' .. tempo(s.resta))
      c.ativo.trocarBonus.onClick = function() enviar('bonus', {slot = slot}) end
      -- ao acabar as 2 horas (como no Tibia atual): troca automatica de bonus ou prey travado
      c.ativo.autoBonus:setChecked(s.auto == 1)
      c.ativo.autoTravar:setChecked(s.auto == 2)
      c.ativo.autoBonus.onCheckChange = function(w, marcado)
        enviar('auto', {slot = slot, modo = marcado and 'bonus' or 'nada'})
      end
      c.ativo.autoTravar.onCheckChange = function(w, marcado)
        enviar('auto', {slot = slot, modo = marcado and 'travar' or 'nada'})
      end
      -- voltar para a escolha: lista nova (gratis a cada 20 horas, senao custa gold); o prey atual acaba
      c.ativo.trocarMonstro:setTooltip((s.gratisEm or 0) > 0 and string.format('Custa %s gold (gratis em %s). O prey atual acaba.', formatar(s.custoLista), tempo(s.gratisEm)) or 'Gratis. O prey atual acaba.')
      c.ativo.trocarMonstro.onClick = function()
        if janela and janela.confirmar == slot then
          janela.confirmar = nil
          enviar('lista', {slot = slot})
        elseif janela then
          janela.confirmar = slot
          janela.status:setText('Clique de novo para confirmar (o prey de ' .. s.monstro .. ' acaba).')
          janela.status:setColor('#ffd98a')
        end
      end
    else
      c.ativo:setVisible(false)
      c.escolha:setVisible(true)
      for i, nome in ipairs(s.opcoes or {}) do
        local b = g_ui.createWidget('PreyOpcao', c.escolha.opcoes)
        b:setText(nome)
        local lk = (s.looks or {})[i] or {}
        if (lk[1] or 0) > 0 then
          b.criatura:setOutfit({type = lk[1], head = lk[2], body = lk[3], legs = lk[4], feet = lk[5], addons = lk[6]})
        end
        b.onClick = function() enviar('escolher', {slot = slot, n = i}) end
      end
      if (s.gratisEm or 0) > 0 then
        c.escolha.novaLista:setText(string.format('Lista nova (%s gold)', formatar(s.custoLista)))
        c.escolha.novaLista:setTooltip('Gratis em ' .. tempo(s.gratisEm))
      else
        c.escolha.novaLista:setText('Lista nova (gratis)')
      end
      c.escolha.novaLista.onClick = function() enviar('lista', {slot = slot}) end
      c.escolha.qualquer.onClick = function() enviar('monstro', {slot = slot, nome = c.escolha.nome:getText()}) end
    end
  end
end

local function onOpcode(protocol, opcode, buffer)
  local ok, p = pcall(function() return json.decode(buffer) end)
  if not ok or type(p) ~= 'table' or not janela then return end
  local d = p.data or {}
  if p.action == 'estado' then
    desenhar(d)
  elseif p.action == 'msg' then
    janela.status:setText(d.texto or '')
    janela.status:setColor(d.erro and '#ff7a6a' or '#7fd67f')
  end
end

function alternar()
  if janela then
    fechar()
    return
  end
  janela = g_ui.displayUI('folgaot_prey')
  janela:show()
  janela:raise()
  janela:focus()
  if botao then botao:setOn(true) end
  enviar('estado')
end

function init()
  ProtocolGame.registerExtendedOpcode(OPCODE, onOpcode)
  connect(g_game, { onGameStart = avisar, onGameEnd = fechar })
  if modules.game_mainpanel and modules.game_mainpanel.addToggleButton then
    botao = modules.game_mainpanel.addToggleButton('preyFolgaButton', tr('Prey'), '/images/options/button_prey', alternar, false, 99996)
  end
  if g_game.isOnline() then avisar() end
end

function terminate()
  ProtocolGame.unregisterExtendedOpcode(OPCODE, onOpcode)
  disconnect(g_game, { onGameStart = avisar, onGameEnd = fechar })
  fechar()
  if botao then botao:destroy() botao = nil end
end
