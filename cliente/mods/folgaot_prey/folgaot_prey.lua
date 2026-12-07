-- FolgaOt: janela do Prey (data/scripts/helblazer/prey.lua, opcode 206) com as abas Tarefas de caca e Loja de tarefas
-- (data/scripts/helblazer/tarefas_caca.lua, opcode 211)
local OPCODE = 206
local OPCODE_TAREFAS = 211
local janela, botao = nil, nil
local aba = 'prey'
local ultimoPrey, ultimoTarefas = nil, nil
local tamanhoGrande = {}
local ICONE = {dano = 'prey_bigdamage', defesa = 'prey_bigdefense', xp = 'prey_bigxp', loot = 'prey_bigloot'}

local function enviar(acao, d)
  local protocolo = g_game.getProtocolGame()
  if protocolo then
    protocolo:sendExtendedOpcode(OPCODE, json.encode({action = acao, data = d or {}}))
  end
end

local function enviarTarefas(acao, d)
  local protocolo = g_game.getProtocolGame()
  if protocolo then
    protocolo:sendExtendedOpcode(OPCODE_TAREFAS, json.encode({action = acao, data = d or {}}))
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

local desenharTarefas, desenharLoja

local function marcarAbas()
  if not janela then return end
  janela.abaPrey:setOn(aba == 'prey')
  janela.abaTarefas:setOn(aba == 'tarefas')
  janela.abaLoja:setOn(aba == 'loja')
  janela.info:setText(aba == 'prey' and 'Cada prey dá um bônus contra o monstro escolhido por 2 horas: dano, defesa, experiência ou loot (de 8 a 40 por cento).'
    or (aba == 'tarefas' and 'Tarefas de caça: escolha um monstro e mate a quantidade pedida (conta para todos que causarem dano). Ao terminar, colete os pontos e troque na Loja de tarefas.'
    or 'Loja de tarefas: troque os pontos das tarefas de caça.'))
end

local function desenhar(d)
  ultimoPrey = d
  if not janela or aba ~= 'prey' then return end
  marcarAbas()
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

local function tempoTarefa(seg)
  seg = math.max(0, tonumber(seg) or 0)
  return string.format('%dh%02d', math.floor(seg / 3600), math.floor(seg % 3600 / 60))
end

desenharTarefas = function(d)
  ultimoTarefas = d
  if not janela then return end
  if aba == 'loja' then return desenharLoja(d) end
  if aba ~= 'tarefas' then return end
  marcarAbas()
  janela.colunas:destroyChildren()
  janela.coringas:setText(string.format('Pontos de tarefa: %d', d.pontos or 0))
  for slot, s in ipairs(d.slots or {}) do
    local c = g_ui.createWidget('TarefaColuna', janela.colunas)
    c.titulo:setText('Tarefa ' .. slot)
    if not s.liberado then
      c.ativo:setVisible(false)
      c.escolha:setVisible(false)
      c.bloqueado:setVisible(true)
    elseif s.monstro ~= '' then
      c.ativo:setVisible(true)
      c.escolha:setVisible(false)
      local lk = s.look or {}
      if (lk[1] or 0) > 0 then
        c.ativo.criatura:setOutfit({type = lk[1], head = lk[2], body = lk[3], legs = lk[4], feet = lk[5], addons = lk[6]})
      end
      c.ativo.monstro:setText(s.monstro)
      c.ativo.barra:setPercent(math.floor(100 * (s.feito or 0) / math.max(1, s.alvo or 1)))
      c.ativo.barra:setText(string.format('%d / %d', s.feito or 0, s.alvo or 0))
      c.ativo.pontos:setText(string.format('Recompensa: %d pontos', s.pontos or 0))
      local pronta = (s.feito or 0) >= (s.alvo or 1)
      c.ativo.coletar:setEnabled(pronta)
      c.ativo.coletar.onClick = function() enviarTarefas('coletar', {slot = slot}) end
      c.ativo.cancelar:setEnabled(not pronta)
      c.ativo.cancelar.onClick = function()
        if janela.confirmar == 'tarefa' .. slot then
          janela.confirmar = nil
          enviarTarefas('lista', {slot = slot})
        else
          janela.confirmar = 'tarefa' .. slot
          janela.status:setText('Clique de novo para cancelar a tarefa de ' .. s.monstro .. ' (sem pontos).')
          janela.status:setColor('#ffd98a')
        end
      end
    else
      c.ativo:setVisible(false)
      c.escolha:setVisible(true)
      local grande = tamanhoGrande[slot] == true
      c.escolha.pequena:setOn(not grande)
      c.escolha.grande:setOn(grande)
      c.escolha.pequena.onClick = function() tamanhoGrande[slot] = false; desenharTarefas(ultimoTarefas) end
      c.escolha.grande.onClick = function() tamanhoGrande[slot] = true; desenharTarefas(ultimoTarefas) end
      for i, op in ipairs(s.opcoes or {}) do
        local b = g_ui.createWidget('PreyOpcao', c.escolha.opcoes)
        local abates = grande and op.abates * 2 or op.abates
        local pts = grande and math.floor(op.pontos * 2.5) or op.pontos
        b:setText(string.format('%s  (%d, %d pts)', op.nome, abates, pts))
        local lk = (s.looks or {})[i] or {}
        if (lk[1] or 0) > 0 then
          b.criatura:setOutfit({type = lk[1], head = lk[2], body = lk[3], legs = lk[4], feet = lk[5], addons = lk[6]})
        end
        b.onClick = function() enviarTarefas('escolher', {slot = slot, n = i, grande = grande}) end
      end
      if (s.gratisEm or 0) > 0 then
        c.escolha.novaLista:setText(string.format('Lista nova (%s gold)', formatar(s.custoLista)))
        c.escolha.novaLista:setTooltip('Gratis em ' .. tempoTarefa(s.gratisEm))
      else
        c.escolha.novaLista:setText('Lista nova (gratis)')
      end
      c.escolha.novaLista.onClick = function() enviarTarefas('lista', {slot = slot}) end
    end
  end
end

desenharLoja = function(d)
  ultimoTarefas = d
  if not janela or aba ~= 'loja' then return end
  marcarAbas()
  janela.colunas:destroyChildren()
  janela.coringas:setText(string.format('Pontos de tarefa: %d', d.pontos or 0))
  local lista = g_ui.createWidget('Panel', janela.colunas)
  lista:setWidth(720)
  lista:setLayout(UIVerticalLayout.create(lista))
  for i, o in ipairs(d.loja or {}) do
    local l = g_ui.createWidget('LojaLinha', lista)
    if (o.item or 0) > 0 then l.item:setItemId(o.item) else l.item:setVisible(false) end
    l.nome:setText(o.nome)
    l.preco:setText(string.format('%d pontos', o.preco))
    l.comprar:setEnabled((d.pontos or 0) >= o.preco)
    l.comprar.onClick = function() enviarTarefas('comprar', {n = i}) end
  end
end

function mostrarAba(nova)
  aba = nova
  if not janela then return end
  janela.confirmar = nil
  janela.status:setText('')
  if aba == 'prey' then
    if ultimoPrey then desenhar(ultimoPrey) end
    enviar('estado')
  else
    if ultimoTarefas then desenharTarefas(ultimoTarefas) end
    enviarTarefas('estado')
  end
end

local function onOpcodeTarefas(protocol, opcode, buffer)
  local ok, p = pcall(function() return json.decode(buffer) end)
  if not ok or type(p) ~= 'table' or not janela then return end
  local d = p.data or {}
  if p.action == 'estado' then
    desenharTarefas(d)
  elseif p.action == 'msg' then
    janela.status:setText(d.texto or '')
    janela.status:setColor(d.erro and '#ff7a6a' or '#7fd67f')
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
  mostrarAba(aba)
end

function init()
  ProtocolGame.registerExtendedOpcode(OPCODE, onOpcode)
  ProtocolGame.registerExtendedOpcode(OPCODE_TAREFAS, onOpcodeTarefas)
  connect(g_game, { onGameStart = avisar, onGameEnd = fechar })
  if modules.game_mainpanel and modules.game_mainpanel.addToggleButton then
    botao = modules.game_mainpanel.addToggleButton('preyFolgaButton', tr('Prey'), '/images/options/button_prey', alternar, false, 99996)
  end
  if g_game.isOnline() then avisar() end
end

function terminate()
  ProtocolGame.unregisterExtendedOpcode(OPCODE, onOpcode)
  ProtocolGame.unregisterExtendedOpcode(OPCODE_TAREFAS, onOpcodeTarefas)
  disconnect(g_game, { onGameStart = avisar, onGameEnd = fechar })
  fechar()
  if botao then botao:destroy() botao = nil end
end
