-- FolgaOt: dados de hunt do servidor (data/scripts/helblazer/analisador.lua, opcode 209) para os analisadores do
-- cliente (modules/game_analyser). No 8.60 os pacotes de analisador do Tibia atual nao existem; o servidor manda:
--   i: impactos {tipo (0 cura, 1 dano causado, 2 dano recebido), valor, elemento, quem bateu}
--   k: mortes {monstro, looktype, cabeca, corpo, pernas, pes, itens}
--   l: loot {id do cliente, quantidade, nome, preco}
--   s: gastos {id do cliente, preco}
--   p: Party Hunt {segundos, id do lider, membros {id, destaque, loot, gastos, dano, cura}, nomes {id, nome}} ou false
local OPCODE = 209
local reseteOriginal, precoOriginal

local function A()
  return modules.game_analyser
end

local function enviar(texto)
  local protocolo = g_game.getProtocolGame()
  if protocolo then
    protocolo:sendExtendedOpcode(OPCODE, texto)
  end
end

local function ola()
  enviar('ola')
end

-- preco do item (do Mercador de Loot) para o analisador, se o jogador nao escolheu outro na Cyclopedia
local function preco(id, valor)
  local cy = modules.game_cyclopedia
  if not cy or not valor or valor <= 0 then return end
  cy.itemsData = cy.itemsData or {}
  cy.itemsData.customSalePrices = cy.itemsData.customSalePrices or {}
  local k = tostring(id)
  if cy.itemsData.customSalePrices[k] == nil then
    cy.itemsData.customSalePrices[k] = valor
  end
end

local function receber(protocol, opcode, buffer)
  local ok, d = pcall(json.decode, buffer)
  local an = A()
  if not ok or type(d) ~= 'table' or not an then return end
  for _, x in ipairs(d.i or {}) do
    pcall(an.onImpactTracker, x[1], x[2], x[3], x[4] ~= '' and x[4] or nil)
  end
  for _, x in ipairs(d.l or {}) do
    preco(x[1], x[4])
    local item = Item.create(x[1], math.max(1, x[2]))
    if item then
      pcall(an.onLootStats, item, x[3])
      -- no 8.60 a Cyclopedia nao tem precos: usa o do servidor quando o analisador ficou com 0
      if (x[4] or 0) > 0 then
        pcall(function()
          local h = an.HuntingAnalyser.lootedItems[x[1]]
          if h and h.price == 0 then an.HuntingAnalyser:updateLootedItemValue(x[1], x[4]) end
          local l = an.LootAnalyser.lootedItems[x[1]]
          if l and l.basePrice == 0 then an.LootAnalyser:updateBasePriceFromLootedItems(x[1], x[4]) end
        end)
      end
    end
  end
  for _, x in ipairs(d.k or {}) do
    local itens = {}
    for _, it in ipairs(x[7] or {}) do
      local item = Item.create(it[1], math.max(1, it[2]))
      if item then itens[#itens + 1] = item end
    end
    pcall(an.onKillTracker, x[1], {type = x[2], head = x[3], body = x[4], legs = x[5], feet = x[6]}, itens)
  end
  for _, x in ipairs(d.s or {}) do
    preco(x[1], x[2])
    local antes = an.SupplyAnalyser and an.SupplyAnalyser.goldValue or 0
    pcall(an.onSupplyTracker, x[1])
    if (x[2] or 0) > 0 then
      pcall(function()
        local h = an.HuntingAnalyser.suppliesItems[x[1]]
        if h and h.price == 0 then
          an.HuntingAnalyser.supplies = an.HuntingAnalyser.supplies + x[2] * h.count
          h.price = x[2]
        end
        if an.SupplyAnalyser.goldValue == antes then
          an.SupplyAnalyser.goldValue = antes + x[2]
          an.SupplyAnalyser.updateBalance = true
        end
      end)
    end
  end
  if d.p ~= nil then
    if d.p then
      local membros, nomes = {}, {}
      for _, m in ipairs(d.p[3] or {}) do membros[#membros + 1] = m end
      for _, n in ipairs(d.p[4] or {}) do nomes[#nomes + 1] = {memberID = n[1], memberName = n[2]} end
      pcall(an.onPartyAnalyzer, d.p[1], d.p[2], 0, membros, nomes)
    end
  end
end

function init()
  ProtocolGame.registerExtendedOpcode(OPCODE, receber)
  connect(g_game, { onGameStart = ola })
  -- os botoes do Party Hunt usam pacotes do Tibia atual: aqui vao pelo opcode
  reseteOriginal = g_game.sendPartyAnalyzerReset
  precoOriginal = g_game.sendPartyAnalyzerPriceType
  g_game.sendPartyAnalyzerReset = function() enviar('reset') end
  g_game.sendPartyAnalyzerPriceType = function() end
  if g_game.isOnline() then ola() end
end

function terminate()
  ProtocolGame.unregisterExtendedOpcode(OPCODE, receber)
  disconnect(g_game, { onGameStart = ola })
  g_game.sendPartyAnalyzerReset = reseteOriginal
  g_game.sendPartyAnalyzerPriceType = precoOriginal
end
