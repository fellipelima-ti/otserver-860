<?php
defined('MYAAC') or die('Direct access not allowed!');
$title = 'Itens';
// dados gerados por tools/gerar_itens.py (copiados pelo instalar-site.sh para /folgaot-itens)
$folgaDados = BASE . 'folgaot-itens/dados.js';
$folgaVersao = is_file($folgaDados) ? filemtime($folgaDados) : 0;
?>
<div class="fo-hero">
	<h1>Itens</h1>
	<p>Todos os equipamentos do FolgaOt: capacetes, armaduras, calças, botas, escudos, armas, amuletos, anéis e mochilas, com atributos, level para usar e quem dropa. Clique num item para ver os detalhes.</p>
</div>

<?php if (!$folgaVersao): ?>
	<div class="fo-aviso">A lista de itens ainda não foi publicada. Rode <code>./instalar-site.sh</code> no servidor.</div>
<?php else: ?>
<div class="fo-itens-cats" id="fo-itens-cats"></div>
<div class="fo-mag-vocs" id="fo-itens-vocs">
	<button type="button" data-v="" class="ativo">Todas as vocações</button>
	<button type="button" data-v="knight">Knight</button>
	<button type="button" data-v="paladin">Paladin</button>
	<button type="button" data-v="sorcerer">Sorcerer</button>
	<button type="button" data-v="druid">Druid</button>
</div>
<div class="fo-best-filtros">
	<input type="text" id="fo-itens-busca" placeholder="Buscar item (ex.: magic plate, boots of haste)..." />
	<select id="fo-itens-ordem">
		<option value="n">Ordem: nome</option>
		<option value="l">Ordem: level</option>
		<option value="forca">Ordem: mais forte</option>
		<option value="$">Ordem: preço no mercador</option>
	</select>
	<label><input type="checkbox" id="fo-itens-drop" /> Só os que algum monstro dropa</label>
</div>
<p class="fo-best-total" id="fo-itens-total"></p>
<div class="fo-mag-lista" id="fo-itens-lista"></div>
<p class="fo-best-mais"><button type="button" id="fo-itens-mais" class="fo-botao fo-botao-dourado">Mostrar mais</button></p>

<div class="fo-mag-modal" id="fo-itens-modal" hidden>
	<div class="fo-mag-caixa fo-itens-caixa" role="dialog" aria-modal="true">
		<button type="button" class="fo-mag-fechar" id="fo-itens-fechar" aria-label="Fechar">&times;</button>
		<div class="fo-mag-detalhes" id="fo-itens-detalhes"></div>
	</div>
</div>

<script src="<?php echo BASE_URL; ?>folgaot-itens/dados.js?v=<?php echo $folgaVersao; ?>"></script>
<script>
(function () {
	var D = window.FOLGA_ITENS || [], CATS = window.FOLGA_ITENS_CATS || [];
	var IMG = '<?php echo BASE_URL; ?>folgaot-itens/img/', V = '?v=<?php echo $folgaVersao; ?>';
	var BEST = '<?php echo getLink('bestiario'); ?>';
	var VOCS = {knight: 'Knight', paladin: 'Paladin', sorcerer: 'Sorcerer', druid: 'Druid'};
	var NOME_CAT = {};
	CATS.forEach(function (c) { NOME_CAT[c[0]] = c[1]; });
	var lista = document.getElementById('fo-itens-lista'), total = document.getElementById('fo-itens-total');
	var busca = document.getElementById('fo-itens-busca'), ordem = document.getElementById('fo-itens-ordem');
	var soDrop = document.getElementById('fo-itens-drop'), mais = document.getElementById('fo-itens-mais');
	var modal = document.getElementById('fo-itens-modal'), detalhes = document.getElementById('fo-itens-detalhes');
	var cat = '', voc = '', POR_PAGINA = 60, mostrando = POR_PAGINA, filtrados = [];

	function esc(t) { return String(t).replace(/[&<>"]/g, function (c) { return {'&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;'}[c]; }); }
	function fmt(n) { return Number(n).toLocaleString('pt-BR'); }
	function sinal(n) { return (n > 0 ? '+' : '') + n; }
	function forca(m) { return (m.ar || 0) * 3 + (m.df || 0) + (m.at || 0) + (m.ed || 0) + (m.va ? m.va[1] / 2 : 0) + (m.sk ? m.sk.length * 3 : 0) + (m.pr ? m.pr.length * 2 : 0) + (m.l || 0) / 20; }

	// resumo curto (cartao) e atributos completos (detalhes)
	function resumo(m) {
		var p = [];
		if (m.at) p.push('Atq ' + m.at + (m.el ? m.el.map(function (e) { return ' +' + e[1] + ' ' + e[0]; }).join('') : ''));
		if (m.va) p.push(m.va[0] + '-' + m.va[1] + ' ' + m.va[2]);
		if (m.df) p.push('Def ' + m.df + (m.ed ? ' ' + sinal(m.ed) : ''));
		if (m.ar) p.push('Arm ' + m.ar);
		if (m.al) p.push('Alc ' + m.al);
		if (m.cs) p.push(m.cs + ' espaços');
		if (m.sk) p.push(m.sk.map(function (s) { return s[0] + ' ' + sinal(s[1]); }).join(', '));
		if (m.vl) p.push('velocidade ' + sinal(m.vl));
		return p.join(' · ');
	}

	function cartao(m, i) {
		return '<button type="button" class="fo-mag-card fo-itens-card" data-i="' + i + '" style="--atraso:' + Math.min(i, 30) * 20 + 'ms">' +
			'<span class="fo-mag-icone fo-itens-icone"><img loading="lazy" src="' + IMG + m.i + '.png' + V + '" alt=""></span>' +
			'<span class="fo-mag-info"><b>' + esc(m.n) + '</b>' +
			'<small>' + esc(NOME_CAT[m.c]) + (m.l ? ' · level ' + m.l : '') + (m.v ? ' · ' + m.v.map(function (v) { return VOCS[v]; }).join(', ') : '') + '</small>' +
			'<small class="fo-itens-res">' + esc(resumo(m) || '-') + '</small></span></button>';
	}

	function filtrar() {
		var q = busca.value.trim().toLowerCase(), o = ordem.value;
		filtrados = D.filter(function (m) {
			if (cat && m.c !== cat) return false;
			if (voc && m.v && m.v.indexOf(voc) < 0) return false;
			if (soDrop.checked && !m.dr) return false;
			return !q || m.n.toLowerCase().indexOf(q) >= 0;
		});
		filtrados.sort(function (a, b) {
			if (o === 'n') return a.n.localeCompare(b.n);
			if (o === 'forca') return forca(b) - forca(a) || a.n.localeCompare(b.n);
			return ((b[o] || 0) - (a[o] || 0)) || a.n.localeCompare(b.n);
		});
		mostrando = POR_PAGINA;
		desenhar();
	}

	var obs = 'IntersectionObserver' in window ? new IntersectionObserver(function (es) {
		es.forEach(function (e) { if (e.isIntersecting) { e.target.classList.add('fo-visivel'); obs.unobserve(e.target); } });
	}, {rootMargin: '0px 0px -30px 0px'}) : null;

	function desenhar() {
		lista.innerHTML = filtrados.slice(0, mostrando).map(cartao).join('');
		total.textContent = filtrados.length + (filtrados.length === 1 ? ' item' : ' itens');
		mais.style.display = filtrados.length > mostrando ? '' : 'none';
		lista.querySelectorAll('.fo-mag-card').forEach(function (c) { obs ? obs.observe(c) : c.classList.add('fo-visivel'); });
	}

	function linha(rotulo, valor) { return valor === '' || valor == null ? '' : '<tr><th>' + rotulo + '</th><td>' + valor + '</td></tr>'; }
	function abrir(m) {
		var drops = m.dr ? '<h3 class="fo-itens-sub">Quem dropa</h3><table class="fo-tabela fo-itens-drops">' + m.dr.map(function (d) {
			return '<tr><td><a href="' + BEST + '#' + encodeURIComponent(d[0]) + '">' + esc(d[0]) + '</a>' + (d[2] ? ' <span class="fo-best-tag">BOSS</span>' : '') +
				'</td><td>' + (d[1] >= 1 ? fmt(Math.round(d[1] * 10) / 10) : String(d[1]).replace('.', ',')) + '%</td></tr>';
		}).join('') + '</table>' + (m.nd > m.dr.length ? '<p class="fo-itens-mais-drops">e mais ' + (m.nd - m.dr.length) + ' monstros.</p>' : '')
			: '<p class="fo-itens-mais-drops">Nenhum monstro dropa este item (vem de quest, NPC, boss ou da Store).</p>';
		detalhes.innerHTML = '<div class="fo-mag-titulo"><span class="fo-mag-icone fo-itens-icone fo-itens-grande"><img src="' + IMG + m.i + '.png' + V + '" alt=""></span><div><h2>' +
			esc(m.n) + '</h2><p>' + esc(NOME_CAT[m.c]) + (m.dm ? ' · duas mãos' : '') + '</p></div></div>' +
			'<table class="fo-tabela">' +
			linha('Ataque', m.at ? m.at + (m.el ? m.el.map(function (e) { return ' + ' + e[1] + ' de ' + e[0]; }).join('') : '') : '') +
			linha('Dano', m.va ? m.va[0] + ' a ' + m.va[1] + ' de ' + m.va[2] : '') +
			linha('Defesa', m.df ? m.df + (m.ed ? ' (' + sinal(m.ed) + ')' : '') : '') +
			linha('Armadura', m.ar || '') +
			linha('Alcance', m.al || '') +
			linha('Chance de acerto', m.hc ? sinal(m.hc) + '%' : '') +
			linha('Bônus', m.sk ? m.sk.map(function (s) { return s[0] + ' ' + sinal(s[1]); }).join(', ') : '') +
			linha('Velocidade', m.vl ? sinal(m.vl) : '') +
			linha('Proteção', m.pr ? m.pr.map(function (p) { return p[0] + ' ' + sinal(p[1]) + '%'; }).join(', ') : '') +
			linha('Espaços', m.cs || '') +
			linha('Level para usar', m.l || '') +
			linha('Vocações', m.v ? m.v.map(function (v) { return VOCS[v]; }).join(', ') : 'Todas') +
			linha('Peso', m.p ? String(m.p).replace('.', ',') + ' oz' : '') +
			linha('Mercador de Loot paga', m.$ ? fmt(m.$) + ' gold' : '') +
			'</table>' + drops;
		modal.hidden = false;
		document.body.classList.add('fo-mag-aberto');
	}
	function fechar() { modal.hidden = true; document.body.classList.remove('fo-mag-aberto'); }

	// abas de categoria, cada uma com o desenho de um item classico dela (ou o mais forte, se nao tiver)
	var ICONE = {capacete: 'golden helmet', armadura: 'magic plate armor', calca: 'golden legs', bota: 'boots of haste',
		escudo: 'mastermind shield', espada: 'magic longsword', machado: 'stonecutter axe', clava: 'thunder hammer',
		distancia: 'royal crossbow', municao: 'infernal bolt', varinha: 'wand of inferno', amuleto: 'amulet of loss',
		anel: 'might ring', mochila: 'LootFOC'};
	var cats = document.getElementById('fo-itens-cats');
	var html = '<button type="button" data-c="" class="ativo"><span>Tudo</span></button>';
	CATS.forEach(function (c) {
		var doCat = D.filter(function (m) { return m.c === c[0]; });
		if (!doCat.length) return;
		doCat.sort(function (a, b) { return forca(b) - forca(a); });
		var icone = doCat.filter(function (m) { return m.n.toLowerCase() === (ICONE[c[0]] || '').toLowerCase(); })[0] || doCat[0];
		html += '<button type="button" data-c="' + c[0] + '"><img src="' + IMG + icone.i + '.png' + V + '" alt=""><span>' + esc(c[1]) + '</span></button>';
	});
	cats.innerHTML = html;
	function grupo(el, attr, set) {
		el.addEventListener('click', function (e) {
			var b = e.target.closest('button');
			if (!b) return;
			el.querySelectorAll('button').forEach(function (x) { x.classList.toggle('ativo', x === b); });
			set(b.dataset[attr]);
			filtrar();
		});
	}
	grupo(cats, 'c', function (c) { cat = c; });
	grupo(document.getElementById('fo-itens-vocs'), 'v', function (v) { voc = v; });

	lista.addEventListener('click', function (e) {
		var c = e.target.closest('.fo-mag-card');
		if (c) abrir(filtrados[+c.dataset.i]);
	});
	document.getElementById('fo-itens-fechar').addEventListener('click', fechar);
	modal.addEventListener('click', function (e) { if (e.target === modal) fechar(); });
	document.addEventListener('keydown', function (e) { if (e.key === 'Escape' && !modal.hidden) fechar(); });
	var t;
	busca.addEventListener('input', function () { clearTimeout(t); t = setTimeout(filtrar, 150); });
	[ordem, soDrop].forEach(function (e) { e.addEventListener('change', filtrar); });
	mais.addEventListener('click', function () { mostrando += POR_PAGINA; desenhar(); });
	filtrar();
})();
</script>
<?php endif; ?>
