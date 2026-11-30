local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid)			npcHandler:onCreatureAppear(cid)			end
function onCreatureDisappear(cid)		npcHandler:onCreatureDisappear(cid)			end
function onCreatureSay(cid, type, msg)	npcHandler:onCreatureSay(cid, type, msg)	end
function onThink()						npcHandler:onThink()						end
keywordHandler:addKeyword({'container'}, StdModule.say, {npcHandler = npcHandler, onlyFocus = true, text = "Vendo gaveteiro, comoda, armario, bau grande, caixa, bau, caixote, barril e cocho."})

keywordHandler:addKeyword({'name'}, StdModule.say, {npcHandler = npcHandler, onlyFocus = true, text = "My name is Nydala. I run this store."})
keywordHandler:addKeyword({'job'}, StdModule.say, {npcHandler = npcHandler, onlyFocus = true, text = "Have you moved to a new home? I'm the specialist for equipping it."})
keywordHandler:addKeyword({'time'}, StdModule.say, {npcHandler = npcHandler, onlyFocus = true, text = "Do you need a clock for your house?"})
keywordHandler:addKeyword({'new'}, StdModule.say, {npcHandler = npcHandler, onlyFocus = true, text = "You mean my specials, don't you?"})
keywordHandler:addKeyword({'offer'}, StdModule.say, {npcHandler = npcHandler, onlyFocus = true, text = "Vendo estatuas, mesas, cadeiras, flores, almofadas, ceramica, instrumentos, decoracao, tapecarias e recipientes."})
keywordHandler:addKeyword({'good'}, StdModule.say, {npcHandler = npcHandler, onlyFocus = true, text = "Vendo estatuas, mesas, cadeiras, flores, almofadas, ceramica, instrumentos, decoracao, tapecarias e recipientes."})
keywordHandler:addKeyword({'sell'}, StdModule.say, {npcHandler = npcHandler, onlyFocus = true, text = "Vendo estatuas, mesas, cadeiras, flores, almofadas, ceramica, instrumentos, decoracao, tapecarias e recipientes."})
keywordHandler:addKeyword({'have'}, StdModule.say, {npcHandler = npcHandler, onlyFocus = true, text = "Vendo estatuas, mesas, cadeiras, flores, almofadas, ceramica, instrumentos, decoracao, tapecarias e recipientes."})
keywordHandler:addKeyword({'furniture'}, StdModule.say, {npcHandler = npcHandler, onlyFocus = true, text = "Vendo estatuas, mesas, cadeiras, flores, almofadas, ceramica, instrumentos, decoracao, tapecarias e recipientes."})
keywordHandler:addKeyword({'equipment'}, StdModule.say, {npcHandler = npcHandler, onlyFocus = true, text = "Vendo estatuas, mesas, cadeiras, flores, almofadas, ceramica, instrumentos, decoracao, tapecarias e recipientes."})
keywordHandler:addKeyword({'special'}, StdModule.say, {npcHandler = npcHandler, onlyFocus = true, text = "Minhas ofertas sao sempre extraordinariamente baratas."})
npcHandler:addModule(FocusModule:new())