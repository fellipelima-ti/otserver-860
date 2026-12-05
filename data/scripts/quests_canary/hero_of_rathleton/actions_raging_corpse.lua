-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local heroRathletonCorpse = Action()
function heroRathletonCorpse.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if target.itemid ~= 8641 then
		return false
	end
	Game.setStorageValue(QS["GlobalStorage.HeroRathleton.LavaCounter"], QC.gsv(QS["GlobalStorage.HeroRathleton.LavaCounter"]) + 1)
	item:remove()
	target:getPosition():sendMagicEffect(CONST_ME_FIREAREA)
	return true
end

heroRathletonCorpse:id(41815)
heroRathletonCorpse:allowFarUse(true)
heroRathletonCorpse:register()
