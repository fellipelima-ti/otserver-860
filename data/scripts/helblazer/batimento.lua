--[[
	FolgaOt - batimento do servidor (para o vigia: tools/vigia_servidor.py)
	A cada 30 segundos grava a hora em folgaot_hoje (chave 'vivo'). Se o servidor travar (processo vivo mas
	parado), o batimento para e o vigia reinicia o servico e avisa no Discord.
	No server save marca 'save' para o vigia saber que o reinicio foi planejado.
]]

local function bater()
	db.asyncQuery(string.format("REPLACE INTO `folgaot_hoje` (`chave`, `valor`) VALUES ('vivo', '%d')", os.time()))
end

function folgaotMarcarSave()
	db.query(string.format("REPLACE INTO `folgaot_hoje` (`chave`, `valor`) VALUES ('save', '%d')", os.time()))
end

local ciclo = GlobalEvent("FolgaOtBatimento")
function ciclo.onThink(interval)
	bater()
	return true
end
ciclo:interval(30000)
ciclo:register()

local iniciar = GlobalEvent("FolgaOtBatimentoInicio")
function iniciar.onStartup()
	db.query([[CREATE TABLE IF NOT EXISTS `folgaot_hoje` (`chave` varchar(20) NOT NULL, `valor` varchar(120) NOT NULL DEFAULT '',
		PRIMARY KEY (`chave`)) ENGINE=InnoDB DEFAULT CHARSET=utf8]])
	bater()
	return true
end
iniciar:register()
