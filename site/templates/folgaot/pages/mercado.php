<?php
defined('MYAAC') or die('Direct access not allowed!');
$title = 'Mercado';

// Mercado do jogo no site: as ofertas sao as da tabela player_shop_items (a mesma do Mercado no depot e das lojas
// de jogador, data/scripts/helblazer/mercado.lua). Aqui so se consulta; a compra e a venda sao no jogo.
// Nomes e imagens dos itens: tools/gerar_mercado.py (site/mercado, copiado pelo instalar-site.sh para /folgaot-mercado)
// e tools/gerar_itens.py (/folgaot-itens).
$TAXA = 10; // HELBLAZER_LOJA.taxa em data/lib/core/helblazer_loja.lua

$folgaNomes = BASE . 'folgaot-mercado/nomes.js';
$folgaVersao = is_file($folgaNomes) ? filemtime($folgaNomes) : 0;

$ofertas = [];
$vendas = [];
try {
	$ofertas = $db->query('SELECT i.`id`, i.`itemid`, i.`count`, i.`price`, i.`currency`, p.`name`
		FROM `player_shop_items` i INNER JOIN `players` p ON p.`id` = i.`player_id`
		ORDER BY i.`id` DESC LIMIT 3000')->fetchAll(PDO::FETCH_ASSOC);
	$vendas = $db->query('SELECT s.`itemid`, s.`count`, s.`total`, s.`currency`, s.`date`
		FROM `player_shop_sales` s ORDER BY s.`id` DESC LIMIT 40')->fetchAll(PDO::FETCH_ASSOC);
} catch (Exception $e) {
	// tabelas ainda nao criadas (o servidor cria na primeira vez que liga)
}

$jsOfertas = [];
foreach ($ofertas as $o) {
	$jsOfertas[] = [(int)$o['itemid'], (int)$o['count'], (int)$o['price'], (int)$o['currency'], $o['name']];
}
$jsVendas = [];
foreach ($vendas as $v) {
	$jsVendas[] = [(int)$v['itemid'], (int)$v['count'], (int)$v['total'], (int)$v['currency'], (int)$v['date']];
}
?>
<div class="fo-hero">
	<h1>Mercado</h1>
	<p>Tudo o que os jogadores estão vendendo agora no Mercado do FolgaOt, com preço em gold ou FolgaCoins.
	Para comprar ou vender, vá a um depot no jogo e abra o <b>Mercado</b> (botão no cliente ou <code>!mercado</code>).
	O vendedor recebe no banco (gold) ou na conta (coins), menos <?php echo $TAXA; ?>% de taxa.</p>
</div>

<?php if (!$folgaVersao): ?>
	<div class="fo-aviso">Os nomes e as imagens dos itens ainda não foram publicados. Rode <code>./instalar-site.sh</code> no servidor.</div>
<?php endif; ?>

<div class="fo-mag-vocs" id="fo-merc-moeda">
	<button type="button" data-m="" class="ativo">Gold e coins</button>
	<button type="button" data-m="0">Só gold</button>
	<button type="button" data-m="1">Só coins</button>
</div>
<div class="fo-best-filtros">
	<input type="text" id="fo-merc-busca" placeholder="Buscar item ou vendedor (ex.: boots of haste)..." />
	<select id="fo-merc-ordem">
		<option value="novo">Ordem: mais novas</option>
		<option value="barato">Ordem: menor preço</option>
		<option value="caro">Ordem: maior preço</option>
		<option value="nome">Ordem: nome do item</option>
	</select>
</div>
<p class="fo-best-total" id="fo-merc-total"></p>
<div class="fo-merc-lista" id="fo-merc-lista"></div>
<p class="fo-best-mais"><button type="button" id="fo-merc-mais" class="fo-botao fo-botao-dourado">Mostrar mais</button></p>

<h2 class="fo-merc-titulo">Últimas vendas</h2>
<div class="fo-merc-lista fo-merc-vendas" id="fo-merc-vendas"></div>

<style>
.fo-merc-lista { display: grid; grid-template-columns: repeat(auto-fill, minmax(260px, 1fr)); gap: 8px; margin: 8px 0; }
.fo-merc-item { display: flex; align-items: center; gap: 10px; padding: 8px 10px; border-radius: 8px;
	background: rgba(0, 0, 0, .25); border: 1px solid rgba(214, 170, 90, .25); }
.fo-merc-img { width: 40px; height: 40px; flex: none; display: flex; align-items: center; justify-content: center;
	background: rgba(0, 0, 0, .3); border-radius: 6px; }
.fo-merc-img img { width: 32px; height: 32px; image-rendering: pixelated; }
.fo-merc-info { min-width: 0; flex: 1; }
.fo-merc-nome { font-weight: bold; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.fo-merc-sub { font-size: 12px; opacity: .8; }
.fo-merc-preco { text-align: right; white-space: nowrap; font-weight: bold; color: #e8c46a; }
.fo-merc-preco.coins { color: #7fd0ff; }
.fo-merc-preco small { display: block; font-weight: normal; font-size: 11px; opacity: .8; color: inherit; }
.fo-merc-titulo { margin-top: 24px; }
.fo-merc-vazio { opacity: .8; padding: 12px 0; }
</style>

<script src="<?php echo BASE_URL; ?>folgaot-mercado/nomes.js?v=<?php echo $folgaVersao; ?>"></script>
<script>
(function () {
	var ITENS = window.FOLGA_MERCADO_ITENS || {};
	var OFERTAS = <?php echo json_encode($jsOfertas, JSON_UNESCAPED_UNICODE); ?>;
	var VENDAS = <?php echo json_encode($jsVendas, JSON_UNESCAPED_UNICODE); ?>;
	var V = '?v=<?php echo $folgaVersao; ?>';
	var PASTAS = {1: '<?php echo BASE_URL; ?>folgaot-itens/img/', 2: '<?php echo BASE_URL; ?>folgaot-mercado/img/'};
	var lista = document.getElementById('fo-merc-lista'), total = document.getElementById('fo-merc-total');
	var busca = document.getElementById('fo-merc-busca'), ordem = document.getElementById('fo-merc-ordem');
	var mais = document.getElementById('fo-merc-mais'), vendas = document.getElementById('fo-merc-vendas');
	var moeda = '', POR_PAGINA = 60, mostrando = POR_PAGINA, filtrados = [];

	function esc(t) { return String(t).replace(/[&<>"]/g, function (c) { return {'&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;'}[c]; }); }
	function nome(id) { return ITENS[id] ? ITENS[id][0] : 'item ' + id; }
	function img(id) {
		var it = ITENS[id];
		return it && it[1] ? '<img src="' + PASTAS[it[1]] + id + '.png' + V + '" alt="" loading="lazy">' : '';
	}
	function num(n) { return Number(n).toLocaleString('pt-BR'); }
	function preco(v, m) { return num(v) + (m == 1 ? ' coins' : ' gold'); }
	function quando(t) {
		var s = Math.max(0, Math.floor(Date.now() / 1000) - t);
		if (s < 3600) { return 'há ' + Math.max(1, Math.floor(s / 60)) + ' min'; }
		if (s < 86400) { return 'há ' + Math.floor(s / 3600) + ' h'; }
		return 'há ' + Math.floor(s / 86400) + ' dia(s)';
	}

	function filtrar() {
		var q = busca.value.trim().toLowerCase();
		filtrados = OFERTAS.filter(function (o) {
			if (moeda !== '' && String(o[3]) !== moeda) { return false; }
			return !q || nome(o[0]).toLowerCase().indexOf(q) >= 0 || o[4].toLowerCase().indexOf(q) >= 0;
		});
		var ord = ordem.value;
		if (ord === 'barato') { filtrados.sort(function (a, b) { return a[3] - b[3] || a[2] - b[2]; }); }
		else if (ord === 'caro') { filtrados.sort(function (a, b) { return b[3] - a[3] || b[2] - a[2]; }); }
		else if (ord === 'nome') { filtrados.sort(function (a, b) { return nome(a[0]).localeCompare(nome(b[0])) || a[2] - b[2]; }); }
		mostrando = POR_PAGINA;
		desenhar();
	}

	function desenhar() {
		total.textContent = filtrados.length + ' oferta(s)' + (OFERTAS.length !== filtrados.length ? ' de ' + OFERTAS.length : '');
		if (!filtrados.length) {
			lista.innerHTML = '<p class="fo-merc-vazio">Nenhuma oferta' + (OFERTAS.length ? ' com esse filtro.' : ' no momento. Seja o primeiro a vender!') + '</p>';
		} else {
			lista.innerHTML = filtrados.slice(0, mostrando).map(function (o) {
				return '<div class="fo-merc-item"><div class="fo-merc-img">' + img(o[0]) + '</div>' +
					'<div class="fo-merc-info"><div class="fo-merc-nome">' + (o[1] > 1 ? o[1] + 'x ' : '') + esc(nome(o[0])) + '</div>' +
					'<div class="fo-merc-sub">Vendedor: ' + esc(o[4]) + '</div></div>' +
					'<div class="fo-merc-preco' + (o[3] == 1 ? ' coins' : '') + '">' + preco(o[2], o[3]) + '<small>cada</small></div></div>';
			}).join('');
		}
		mais.style.display = filtrados.length > mostrando ? '' : 'none';
	}

	vendas.innerHTML = VENDAS.length ? VENDAS.map(function (v) {
		return '<div class="fo-merc-item"><div class="fo-merc-img">' + img(v[0]) + '</div>' +
			'<div class="fo-merc-info"><div class="fo-merc-nome">' + (v[1] > 1 ? v[1] + 'x ' : '') + esc(nome(v[0])) + '</div>' +
			'<div class="fo-merc-sub">' + quando(v[4]) + '</div></div>' +
			'<div class="fo-merc-preco' + (v[3] == 1 ? ' coins' : '') + '">' + preco(v[2], v[3]) + '<small>total</small></div></div>';
	}).join('') : '<p class="fo-merc-vazio">Nenhuma venda ainda.</p>';

	document.querySelectorAll('#fo-merc-moeda button').forEach(function (b) {
		b.addEventListener('click', function () {
			document.querySelectorAll('#fo-merc-moeda button').forEach(function (x) { x.classList.remove('ativo'); });
			b.classList.add('ativo');
			moeda = b.getAttribute('data-m');
			filtrar();
		});
	});
	busca.addEventListener('input', filtrar);
	ordem.addEventListener('change', filtrar);
	mais.addEventListener('click', function () { mostrando += POR_PAGINA; desenhar(); });
	filtrar();
})();
</script>
