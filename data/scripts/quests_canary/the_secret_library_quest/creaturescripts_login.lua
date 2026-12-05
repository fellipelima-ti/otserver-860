-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local creaturescripts_library_login = CreatureEvent("loginLibrary")

function creaturescripts_library_login.onLogin(player)
	player:registerEvent("killingLibrary")
	return true
end

creaturescripts_library_login:register()
