-- FolgaOt: janela do Mercado (marketplace) no depot. Conversa com o servidor pelo opcode 203
-- (data/scripts/helblazer/mercado.lua). Botao "Mercado" no painel; o servidor so abre perto de um depot.
local OPCODE = 203
local janela, botao = nil, nil
local aba = 'comprar'
local pagina, totalPaginas = 1, 1
local escolhido = nil -- item escolhido na aba Vender

local function enviar(acao, dados)
  local protocolo = g_game.getProtocolGame()
  if protocolo then
    protocolo:sendExtendedOpcode(OPCODE, json.encode({action = acao, data = dados or {}}))
  end
end

local function avisar()
  enviar('ola')
end

local function formatar(n)
  local s = tostring(math.floor(tonumber(n) or 0))
  local r
  repeat
    s, r = s:gsub('^(%d+)(%d%d%d)', '%1.%2')
  until r == 0
  return s
end

local ultimaMsg = 0

-- texto de rodape; depois de uma mensagem do servidor, o texto normal espera 4 s para nao apagar a mensagem
local function status(texto, erro, doServidor)
  if not doServidor and g_clock.millis() - ultimaMsg < 4000 then
    return
  end
  if doServidor then
    ultimaMsg = g_clock.millis()
  end
  if janela then
    janela.status:setText(texto or '')
    janela.status:setColor(erro and '#ff7a6a' or '#c8bba8')
  end
end

local function limpar()
  if janela then
    janela.lista:destroyChildren()
  end
end

local function linha(item, nome, info)
  local w = g_ui.createWidget('MercadoLinha', janela.lista)
  w.item:setItemId(item)
  w.nome:setText(nome)
  w.info:setText(info)
  return w
end

function marcarAba(qual)
  for nome, id in pairs({comprar = 'abaComprar', vender = 'abaVender', minhas = 'abaMinhas'}) do
    janela[id]:setColor(nome == qual and '#ffd98a' or '#a89a88')
  end
end

function fechar()
  if janela then
    janela:destroy()
    janela = nil
  end
  if botao then
    botao:setOn(false)
  end
end

function mostrar(qual)
  if not janela then
    return
  end
  aba = qual
  janela.barra:setVisible(qual == 'comprar')
  janela.venda:setVisible(qual == 'vender')
  marcarAba(qual)
  limpar()
  if qual == 'comprar' then
    buscar(pagina)
  elseif qual == 'vender' then
    escolhido = nil
    janela.venda.escolhido:setText('Escolha um item abaixo')
    enviar('venda')
  else
    enviar('minhas')
  end
end

function buscar(p)
  if not janela then
    return
  end
  enviar('buscar', {texto = janela.barra.busca:getText(), pagina = p or 1})
end

function mudarPagina(d)
  local p = math.max(1, math.min(totalPaginas, pagina + d))
  if p ~= pagina then
    buscar(p)
  end
end

function vender()
  if not janela or not escolhido then
    return status('Escolha primeiro um item da lista.', true)
  end
  local v = janela.venda
  enviar('vender', {chave = escolhido, qtd = tonumber(v.vendaQtd:getText()) or 1, preco = tonumber(v.vendaPreco:getText()) or 0,
    moeda = v.vendaCoins:isChecked() and 'coins' or 'gold'})
end

local function desenharOfertas(d)
  limpar()
  pagina = d.pagina or 1
  totalPaginas = math.max(1, math.ceil((d.total or 0) / (d.porPagina or 40)))
  janela.barra.pagina:setText(pagina .. '/' .. totalPaginas)
  if #(d.ofertas or {}) == 0 then
    status('Nada a venda com esse nome.')
  else
    status((d.total or 0) .. ' oferta(s) no Mercado.')
  end
  for _, o in ipairs(d.ofertas or {}) do
    local w = linha(o.item, o.nome, string.format('%s x  -  %s %s cada  -  %s', formatar(o.qtd), formatar(o.preco), o.moeda, o.vendedor))
    w.acao:setText('Comprar')
    w.acao.onClick = function()
      enviar('comprar', {id = o.id, qtd = tonumber(w.qtd:getText()) or 1})
    end
  end
end

local function desenharVenda(d)
  limpar()
  if #(d.itens or {}) == 0 then
    status('Nada na sua mochila pode ir a venda (itens com marca, texto ou tempo de uso nao entram).')
  else
    status(string.format('Escolha o item, a quantidade e o preco por unidade. Taxa de %d%% na venda; ate %d ofertas.', d.taxa or 10, d.max or 20))
  end
  for _, it in ipairs(d.itens or {}) do
    local w = linha(it.item, it.nome, formatar(it.qtd) .. ' na mochila')
    w.qtd:setVisible(false)
    w.acao:setText('Escolher')
    w.acao.onClick = function()
      escolhido = it.chave
      janela.venda.escolhido:setText(it.nome)
      janela.venda.vendaQtd:setText(tostring(it.qtd))
    end
  end
end

local function desenharMinhas(d)
  limpar()
  status(string.format('%d de %d ofertas. Elas tambem aparecem na sua loja (!loja).', #(d.ofertas or {}), d.max or 20))
  for _, o in ipairs(d.ofertas or {}) do
    local w = linha(o.item, o.nome, string.format('%s x  -  %s %s cada', formatar(o.qtd), formatar(o.preco), o.moeda))
    w.qtd:setVisible(false)
    w.acao:setText('Retirar')
    w.acao.onClick = function()
      enviar('retirar', {id = o.id})
    end
  end
end

local function mostrarSaldo(s)
  if janela and s then
    janela.saldo:setText(string.format('Gold: %s   Coins: %s', formatar(s.gold), formatar(s.coins)))
  end
end

local function onOpcode(protocol, opcode, buffer)
  local ok, p = pcall(function() return json.decode(buffer) end)
  if not ok or type(p) ~= 'table' then
    return
  end
  local d = p.data or {}
  if p.action == 'abrir' then
    if not janela then
      janela = g_ui.displayUI('folgaot_mercado')
    end
    janela:show()
    janela:raise()
    janela:focus()
    if botao then
      botao:setOn(true)
    end
    mostrarSaldo(d.saldo)
    aba = 'comprar'
    janela.barra:setVisible(true)
    janela.venda:setVisible(false)
    marcarAba('comprar')
    janela.barra.busca.onEnter = function() buscar(1) end
    desenharOfertas(d)
  elseif not janela then
    return
  elseif p.action == 'lista' and aba == 'comprar' then
    desenharOfertas(d)
  elseif p.action == 'venda' and aba == 'vender' then
    desenharVenda(d)
  elseif p.action == 'minhas' and aba == 'minhas' then
    desenharMinhas(d)
  elseif p.action == 'saldo' then
    mostrarSaldo(d)
    if aba == 'comprar' then
      buscar(pagina)
    end
  elseif p.action == 'msg' then
    status(d.texto, d.erro, true)
  end
end

local function alternar()
  if janela then
    fechar()
  else
    enviar('abrir')
  end
end

function init()
  ProtocolGame.registerExtendedOpcode(OPCODE, onOpcode)
  connect(g_game, { onGameStart = avisar, onGameEnd = fechar })
  if modules.game_mainpanel and modules.game_mainpanel.addToggleButton then
    botao = modules.game_mainpanel.addToggleButton('mercadoButton', tr('Mercado (no depot)'), '/images/topbuttons/shop', alternar, false, 99998)
  end
  if g_game.isOnline() then
    avisar()
  end
end

function terminate()
  ProtocolGame.unregisterExtendedOpcode(OPCODE, onOpcode)
  disconnect(g_game, { onGameStart = avisar, onGameEnd = fechar })
  fechar()
  if botao then
    botao:destroy()
    botao = nil
  end
end
