--[[
	FolgaOt - avisos no Discord
	O servidor grava os avisos na tabela folgaot_avisos; o servico folgaot-discord da VPS (tools/discord_avisos.py)
	le a tabela e manda para o webhook do Discord. Configurar na VPS: ./configurar-discord.sh
	folgaotAvisoDiscord(texto) grava um aviso (de qualquer script).
]]

local tabelaOk = false
local function instalar()
	db.query([[CREATE TABLE IF NOT EXISTS `folgaot_avisos` (
		`id` int NOT NULL AUTO_INCREMENT, `quando` int NOT NULL, `texto` varchar(500) NOT NULL, `enviado` tinyint NOT NULL DEFAULT 0,
		PRIMARY KEY (`id`), KEY (`enviado`)) ENGINE=InnoDB DEFAULT CHARSET=utf8]])
	tabelaOk = true
end

function folgaotAvisoDiscord(texto)
	if not tabelaOk then
		instalar()
	end
	db.asyncQuery(string.format("INSERT INTO `folgaot_avisos` (`quando`, `texto`) VALUES (%d, %s)", os.time(), db.escapeString(texto)))
end

local iniciar = GlobalEvent("FolgaOtDiscordIniciar")
function iniciar.onStartup()
	instalar()
	db.query("DELETE FROM `folgaot_avisos` WHERE `quando` < " .. (os.time() - 7 * 86400))
	folgaotAvisoDiscord(":green_circle: **O FolgaOt esta online!** Venha jogar.")
	return true
end
iniciar:register()
