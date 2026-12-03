-- FolgaOt: janela do treino offline (o servidor manda as opcoes pelo opcode 202 ao usar a estatua)
local OPCODE = 202
local janela = nil

-- avisa o servidor que este cliente tem a janela (sem o aviso, o servidor explica o !treinar no chat)
local function avisar()
  local protocolo = g_game.getProtocolGame()
  if protocolo then
    protocolo:sendExtendedOpcode(OPCODE, json.encode({action = "ola"}))
  end
end

function init()
  ProtocolGame.registerExtendedOpcode(OPCODE, onOpcode)
  connect(g_game, { onGameStart = avisar, onGameEnd = fechar })
  if g_game.isOnline() then
    avisar()
  end
end

function terminate()
  ProtocolGame.unregisterExtendedOpcode(OPCODE, onOpcode)
  disconnect(g_game, { onGameStart = avisar, onGameEnd = fechar })
  fechar()
end

function fechar()
  if janela then
    janela:destroy()
    janela = nil
  end
end

local function escolher(chave)
  local protocolo = g_game.getProtocolGame()
  if protocolo then
    protocolo:sendExtendedOpcode(OPCODE, json.encode({action = "treinar", data = {chave = chave}}))
  end
  fechar()
end

function onOpcode(protocol, opcode, buffer)
  local ok, pacote = pcall(function() return json.decode(buffer) end)
  if not ok or type(pacote) ~= "table" or pacote.action ~= "escolher" then
    return
  end
  fechar()
  janela = g_ui.displayUI('folgaot_treino')
  for _, op in ipairs((pacote.data or {}).opcoes or {}) do
    local b = g_ui.createWidget('Button', janela:getChildById('botoes'))
    b:setText(op.nome)
    b:setHeight(26)
    b.onClick = function() escolher(op.chave) end
  end
  janela:raise()
  janela:focus()
end
