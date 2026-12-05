<?php
defined('MYAAC') or die('Direct access not allowed!');
$title = 'Monstros e loot';
// dados gerados por tools/gerar_bestiario.py (copiados pelo instalar-site.sh para /folgaot-bestiario)
$folgaDados = BASE . 'folgaot-bestiario/dados.js';
$folgaVersao = is_file($folgaDados) ? filemtime($folgaDados) : 0;
?>
<div class="fo-hero">
	<h1>Monstros e loot</h1>
	<p>Todos os monstros do FolgaOt, com vida, experiência e os itens que eles dropam. Clique em um monstro para ver o loot.</p>
</div>

<?php if (!$folgaVersao): ?>
	<div class="fo-aviso">A lista de monstros ainda não foi publicada. Rode <code>./instalar-site.sh</code> no servidor.</div>
<?php else: ?>
<div class="fo-best-filtros">
	<input type="text" id="fo-best-busca" placeholder="Buscar monstro ou item (ex.: dragon, magic plate armor)..." />
	<select id="fo-best-ordem">
		<option value="n">Ordem: nome</option>
		<option value="e">Ordem: experiência</option>
		<option value="v">Ordem: vida</option>
	</select>
	<label><input type="checkbox" id="fo-best-mapa" checked /> Só os que nascem no mapa</label>
	<label><input type="checkbox" id="fo-best-boss" /> Só bosses</label>
</div>
<p class="fo-best-total" id="fo-best-total"></p>
<div class="fo-best-lista" id="fo-best-lista"></div>
<p class="fo-best-mais"><button type="button" id="fo-best-mais" class="fo-botao fo-botao-dourado">Mostrar mais</button></p>

<script src="<?php echo BASE_URL; ?>folgaot-bestiario/dados.js?v=<?php echo $folgaVersao; ?>"></script>
<script>
(function () {
	var D = window.FOLGA_BESTIARIO || [];
	var IMG = '<?php echo BASE_URL; ?>folgaot-bestiario/img/';
	var busca = document.getElementById('fo-best-busca'), ordem = document.getElementById('fo-best-ordem');
	var soMapa = document.getElementById('fo-best-mapa'), soBoss = document.getElementById('fo-best-boss');
	var lista = document.getElementById('fo-best-lista'), total = document.getElementById('fo-best-total');
	var mais = document.getElementById('fo-best-mais');
	var POR_PAGINA = 60, mostrando = POR_PAGINA, filtrados = [];

	function esc(t) { return String(t).replace(/[&<>"]/g, function (c) { return {'&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;'}[c]; }); }
	function fmt(n) { return Number(n).toLocaleString('pt-BR'); }
	function chance(c) { return c >= 1 ? fmt(Math.round(c * 10) / 10) + '%' : (c > 0 ? String(c).replace('.', ',') + '%' : '-'); }

	function cartao(m) {
		var img = m.i ? '<img loading="lazy" src="' + IMG + 'm/' + (m.i.indexOf('.') < 0 ? m.i + '.png' : m.i) + '" alt="">' : '';
		var loot = m.l.length ? m.l.map(function (it) {
			return '<tr><td><img loading="lazy" src="' + IMG + 'i/' + it[1] + '.png" alt=""></td><td>' + esc(it[0]) +
				'</td><td>' + (it[3] > 1 ? '1-' + it[3] : '1') + '</td><td>' + chance(it[2]) + '</td></tr>';
		}).join('') : '<tr><td colspan="4">Este monstro não dropa itens.</td></tr>';
		return '<details class="fo-best-card"><summary><span class="fo-best-img">' + img + '</span><span class="fo-best-info"><b>' +
			esc(m.n) + (m.b ? ' <span class="fo-best-tag">BOSS</span>' : '') + '</b><small>Vida ' + fmt(m.v) + ' &middot; Exp ' + fmt(m.e) +
			(m.s ? ' &middot; no mapa: ' + fmt(m.s) + 'x' : '') + ' &middot; ' + m.l.length + (m.l.length === 1 ? ' item' : ' itens') + '</small></span></summary>' +
			'<table class="fo-tabela fo-best-loot"><tr><th></th><th>Item</th><th>Qtd</th><th>Chance</th></tr>' + loot + '</table></details>';
	}

	function filtrar() {
		var q = busca.value.trim().toLowerCase(), o = ordem.value;
		filtrados = D.filter(function (m) {
			if (soMapa.checked && !m.s && !m.b) return false;
			if (soBoss.checked && !m.b) return false;
			if (!q) return true;
			if (m.n.toLowerCase().indexOf(q) >= 0) return true;
			for (var i = 0; i < m.l.length; i++) if (m.l[i][0].toLowerCase().indexOf(q) >= 0) return true;
			return false;
		});
		filtrados.sort(function (a, b) { return o === 'n' ? a.n.localeCompare(b.n) : b[o] - a[o]; });
		mostrando = POR_PAGINA;
		desenhar();
	}

	function desenhar() {
		lista.innerHTML = filtrados.slice(0, mostrando).map(cartao).join('');
		total.textContent = filtrados.length + (filtrados.length === 1 ? ' monstro' : ' monstros');
		mais.style.display = filtrados.length > mostrando ? '' : 'none';
		var q = busca.value.trim().toLowerCase();
		if (q) { // ao buscar um item, ja abre o monstro que dropa
			lista.querySelectorAll('details').forEach(function (d) {
				if (d.querySelector('summary b').textContent.toLowerCase().indexOf(q) < 0) d.open = true;
			});
		}
	}

	var t;
	busca.addEventListener('input', function () { clearTimeout(t); t = setTimeout(filtrar, 200); });
	[ordem, soMapa, soBoss].forEach(function (e) { e.addEventListener('change', filtrar); });
	mais.addEventListener('click', function () { mostrando += POR_PAGINA; desenhar(); });
	// link vindo da pagina Itens (#nome do monstro): ja abre filtrado
	if (location.hash.length > 1) {
		busca.value = decodeURIComponent(location.hash.slice(1));
		soMapa.checked = false;
	}
	filtrar();
})();
</script>
<?php endif; ?>
