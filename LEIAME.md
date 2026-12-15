# FolgaOt (8.60)

> O servidor se chamava Helblazer OT. Os nomes internos (serviço `helblazer`, banco `helblazer`, pasta `/opt/helblazer` e os arquivos `helblazer*`) continuam iguais, para não quebrar instalações que já existem.

Servidor de Tibia 8.60 baseado no **TFS 1.5, downgrade 8.60 do Nekiro**, com correções e o sistema de teleportes do FolgaOt.

| Configuração | Valor |
|---|---|
| Versão do cliente | 8.60 |
| Experiência | 50x (fixa) |
| Skill | 10x |
| Magic level | 5x |
| Loot | 2x |
| Tipo de mundo | PvP normal |
| Portas | 7171 (login) e 7172 (jogo) |

## Instalação no Ubuntu (22.04 ou 24.04)

Entre na VPS por SSH e rode:

```bash
sudo apt-get install -y git
sudo git clone https://github.com/fellipelima-ti/otserver-860.git /opt/helblazer
cd /opt/helblazer
sudo ./install.sh
```

O `install.sh` faz tudo:

1. Instala as dependências e o MariaDB
2. Compila o servidor
3. Cria o banco `helblazer` com uma senha aleatória e importa as tabelas
4. Gera o `config.lua` com o IP público da VPS (para forçar um IP: `sudo ./install.sh 1.2.3.4`)
5. Cria o serviço `helblazer`, que liga sozinho no boot e reinicia se o servidor cair
6. Libera as portas 7171 e 7172 no UFW

> Se a hospedagem tiver firewall no painel, libere lá também as portas **7171 e 7172 TCP**.

**Atenção:** o servidor precisa ficar em `/opt/helblazer` (ou outra pasta fora de `/root` e `/home`). O script recusa outras pastas porque o usuário do serviço não conseguiria ler os arquivos.

## Criar contas

Não existe "account manager" no TFS. Crie as contas pelo terminal:

```bash
sudo ./criar-conta.sh minhaconta minhasenha "Nome Do Char" knight
```

Vocações: `sorcerer`, `druid`, `paladin`, `knight`. O personagem começa no level 8, em **Thais** (a cidade principal).

Para a **sua conta de administrador (God)**, coloque `--admin` no final:

```bash
sudo ./criar-conta.sh admin SenhaForte123 "GM Folga" sorcerer --admin
```

Ou instale o site (abaixo) para os jogadores criarem conta e personagem sozinhos.

## Site (criar conta, ranking, quem está online)

O site usa o **MyAAC**. Depois do `install.sh`, rode:

```bash
sudo ./instalar-site.sh
```

Depois abra **http://localhost/install** no navegador e siga o assistente:

1. Idioma: *Brazilian Portuguese*.
2. Configuração: em **Caminho da pasta do servidor**, coloque `/opt/helblazer`. Em **Fuso horário**, escolha `America/Sao_Paulo`. Em **Client**, escolha `8.60`.
3. Importar schema: só aguarde.
4. Conta de administrador: crie uma conta **nova** para o site (ex.: `adminsite`). Ela entra no painel em **http://localhost/admin**.

Pronto: os jogadores criam conta e personagem em **http://localhost** (de outro PC, troque `localhost` pelo IP do servidor). Os personagens nascem no templo de Thais, no level 8.

**Tema do FolgaOt:** o site usa o tema próprio `folgaot` (fundo escuro, vermelho e dourado, com a arte do FolgaOt no topo). Ele traz:
- **Laterais:** login, status do servidor, top 5 level e atalhos para os sistemas;
- **Páginas próprias:** Sistemas, VIP e Store (mostra o saldo de FOC e os dias de VIP de quem está logado), Bosses, Comandos, Regras e Baixar cliente;
- **Celular:** o layout se ajusta à tela.

O `instalar-site.sh` copia o tema e o servidor ativa ele ao ligar. Se o site já estava instalado, rode `sudo ./instalar-site.sh` de novo para receber o tema (o resto é mantido). Os arquivos ficam em `site/templates/folgaot/`. Para voltar ao tema antigo: painel do MyAAC, Settings, Template.

- Os personagens-modelo do site ("Knight Sample" etc.) são acertados sozinhos quando o servidor liga (`data/scripts/helblazer/site.lua`).
- O MyAAC não entende `= nil` no `config.lua`. Por isso a linha `experienceStages = nil` fica comentada (dá no mesmo). O `instalar-site.sh` faz isso sozinho.

**Kit de GM:** com um personagem God, digite `/kit` no jogo para receber 10 kk de gold no banco, o set completo da vocação (equipado) e uma mochila com poções e runas. `/kit Nome` dá o kit para outro jogador online. Fica em `data/scripts/helblazer/kit_gm.lua`.

## Comandos do dia a dia

| O que fazer | Comando |
|---|---|
| Ver o console ao vivo | `journalctl -u helblazer -f` |
| Reiniciar | `sudo systemctl restart helblazer` |
| Parar | `sudo systemctl stop helblazer` |
| Ligar | `sudo systemctl start helblazer` |
| Atualizar depois de mudanças no GitHub | `cd /opt/helblazer && sudo git pull && sudo ./install.sh` |

O `install.sh` pode ser rodado de novo sem perigo: ele **não apaga** o banco nem troca a senha.

## Como os jogadores conectam

**Recomendado: OTClient Redemption** (gráfico melhor que o cliente original: luz e sombras, antialiasing, andar suave, FPS alto e interface moderna, com os mesmos sprites do 8.60).

1. Baixe o OTClient Redemption para Windows em [github.com/mehah/otclient/releases](https://github.com/mehah/otclient/releases) e extraia numa pasta.
2. Crie dentro dela a pasta `data/things/860/` e copie para lá o `Tibia.dat` e o `Tibia.spr` do cliente Tibia 8.60.
3. Abra o OTClient e entre com:
   - Server: IP do servidor (`127.0.0.1` se o servidor roda no mesmo PC)
   - Port: `7171`
   - Client version: `860`
4. Copie o conteúdo da pasta `cliente/` deste repositório para dentro da pasta do OTClient (substituindo): fundo e nome do FolgaOt, servidor já configurado, português e gráficos no máximo (veja `cliente/LEIAME.md`).
5. Para deixar mais bonito, abra **Options → Graphics**: deixe *Antialiasing* em **Smooth Retro** e confira se as luzes (*Enable lights*) estão ligadas.

**Alternativa: cliente Tibia 8.60 original** com o **OTLand IP Changer**. Cadastre o `Tibia.exe` em *Settings → Add new Tibia client* (versão `8.60`), escolha a versão, coloque o IP e clique em *Apply*. Se aparecer *"Video surface allocation failed (Error Code 13)"*, marque *Force graphics engine → OpenGL* no Settings do IP Changer.

## Viagens entre cidades

**Thais é a cidade principal**: todo personagem novo nasce lá.

Não existe teleporte para cidades: as viagens são feitas falando com o **Marinheiro Folga**. Ele fica no barco de cada porto e no templo das nossas 5 cidades, que não têm porto.

- Fale `hi` e o nome da cidade (ex.: `edron`), depois `sim`. Cada viagem custa **100 gold**, pagos da mochila ou do banco.
- Destinos: Thais, Venore, Carlin, Ab'Dendriel, Kazordoon, Edron, Darashia, Ankrahmun, Port Hope, Liberty Bay, Svargrond, Yalahar, Gengia, Oken, Trekolt, Rhyves, Varak, Jorvik e Saund.
- Com battle, o marinheiro não deixa embarcar.
- Lista, posições e preço ficam em `data/lib/core/helblazer_viagens.lua`. Os spawns dos marinheiros ficam em `tools/spawns_extras.xml`.

**Hunts pelo `!tp`.** O comando `!tp` continua levando às hunts (trolls, rotworms, orcs, amazons, ghouls, cyclops, spiders, dragons, vampires e demons), com level mínimo e algumas cobrando gold. Só funciona em protection zone e sem battle. Os destinos ficam em `data/scripts/helblazer/teleports.lua`.

## Vocações e promoções

Não precisa de premium para promover. Existem duas promoções:

| Vocação | 1ª promoção (level 20, 20k) | 2ª promoção (level 150, 150k) |
|---|---|---|
| Sorcerer | Master Sorcerer | **Arch Sorcerer** |
| Druid | Elder Druid | **Ancient Druid** |
| Paladin | Royal Paladin | **Divine Paladin** |
| Knight | Elite Knight | **Supreme Knight** |

**Como promover:**
- Comando `!promote` mostra a próxima promoção, o level e o preço. `!promote sim` confirma.
- Ou fale `hi` e depois `promocao` com o NPC **The Forgotten King**, que fica no templo de Thais e no templo de Trekolt.
- O gold sai da mochila ou do banco.

Level e preço ficam em `data/lib/core/helblazer.lua` (`HELBLAZER_PROMOCOES`).

**Bônus da 2ª promoção** (em relação à 1ª):

| Vocação | HP/level | Mana/level | Regeneração | Outros |
|---|---|---|---|---|
| Arch Sorcerer / Ancient Druid | 5 | 35 (antes 30) | mana +50% | magic level sobe ~5% mais rápido |
| Divine Paladin | 12 (antes 10) | 17 (antes 15) | HP e mana +20% | distance sobe mais rápido, +5% de dano à distância |
| Supreme Knight | 18 (antes 15) | 5 | HP +50% | skills de melee e shielding sobem mais rápido, +5% de dano melee |

A 2ª promoção herda **todas** as magias, armas, wands/rods, poções e equipamentos da vocação. Os valores ficam em `data/XML/vocations.xml` (ids 9 a 12).

## Magias exclusivas do FolgaOt

Duas magias por vocação, que só existem aqui. Valem para as três vocações da linha (ex.: Knight, Elite Knight e Supreme Knight) e não precisam ser compradas.

| Vocação | Magia | Palavras | Level | Mana | O que faz |
|---|---|---|---|---|---|
| Knight | Golpe da Lua Vermelha | `exori lua` | 70 | 180 | corte em volta (3x3), dano físico pelo skill e pela arma |
| Knight | Grito do Guerreiro | `utito folga` | 50 | 220 | +20% de skill corpo a corpo por 12 s |
| Paladin | Chuva de Flechas | `exevo flecha` | 70 | 320 | flechas em área no alvo, dano pelo distance |
| Paladin | Luz Divina | `exura folga` | 60 | 260 | cura forte e tira paralisia |
| Sorcerer | Tempestade Elétrica | `exevo folga vis` | 80 | 750 | área grande de energia em volta |
| Sorcerer | Explosão Rubra | `exori folga flam` | 60 | 140 | golpe de fogo forte em um alvo |
| Druid | Raízes da Terra | `exevo folga tera` | 80 | 700 | área de terra em volta que prende os inimigos por 3 s |
| Druid | Bênção da Floresta | `exura gran folga` | 60 | 300 | cura forte e tira veneno e paralisia |

Os efeitos visuais são novos e vêm do pacote de sprites do cliente FolgaOt. Num cliente sem o pacote, o servidor troca esses efeitos por um efeito clássico e a magia funciona igual. Valores e fórmulas ficam em `data/scripts/spells/folgaot.lua`.

## Magias do Tibia atual

Além das magias do 8.60 e das exclusivas do FolgaOt, o servidor tem **78 magias do Tibia atual** (planilha de magias por vocação, sem a vocação Monk). Level, mana, cooldown e vocação seguem a planilha; a força foi ajustada para combinar com as magias do 8.60. A lista de magias do OTClient também sai sem as magias de Monk (o `montar-cliente.sh` tira).

- **Ataque:** strikes fracos de level 1 (`exori infir vis`, `exori infir tera`...), strong e ultimate strikes (`exori gran/max flam/vis/frigo/tera`), ondas, bursts de level 300 (`exevo ulus frigo/tera`), magias de knight por arma (`exori ico`, `exori min`, `exori gran ico`, `exori amp kor`), de paladin (`exori gran con`, `exori dir san`, `exevo tempo mas san`) e dano contínuo (`utori pox/flam/vis/mort/kor/san`).
- **Cura:** `exura infir`, `exura ico`, `exura med ico`, `exura gran ico`, `exura gran san`, `exura max vita`, `exura gran sio "nome"`, `utura`, `utura gran`, `utura sio` e remédios (`exana vis/flam/kor/mort`, `exana vita`).
- **Suporte:** bônus (`utito dru`, `utori con`, `uteta flam/vis/mort`...), desafios (`exeta amp res`, `exana amp res`), auras que enfraquecem monstros (`exori moe tempo`, `exori kor tempo`), avatares de level 300 (`uteta res dru/eq/sac/ven`: 15 s com 40% menos dano), familiares de level 200 (`utevo gran res dru/eq/sac/ven`: 15 min), `exiva moe res` e conjuração (`adori min vis`, `exevo gran mort`).
- **Gift of Life** (passiva, level 300+): uma vez a cada 30 minutos, um golpe mortal deixa o jogador com 20% da vida.

Arquivos: `data/scripts/spells/tibia_atual.lua` (magias), `data/scripts/helblazer/magias_efeitos.lua` (avatar, auras e Gift of Life) e `data/scripts/monsters/folgaot/familiares.lua`.

## Loja de jogador

Qualquer jogador pode montar uma loja na cidade. Um vendedor com a roupa dele, chamado **"Loja de Fulano"**, fica parado vendendo o tempo todo: com o dono online, offline ou caçando. A loja continua no lugar depois de reiniciar o servidor.

**Para vender:**

| Comando | O que faz |
|---|---|
| `!loja` | Mostra a ajuda e a situação da sua loja |
| `!loja abrir` | Coloca o vendedor no piso **à sua frente** (precisa ser protection zone da cidade, fora de casas) |
| `!loja vender 500` | Põe à venda o item do **slot da flecha** por 500 gold cada (se for um monte, vende o monte inteiro) |
| `!loja vender 20 coins` | O mesmo, cobrando em coins |
| `!loja itens` | Lista o que está à venda, com números |
| `!loja remover 2` | Devolve o item número 2 para a sua mochila |
| `!loja fechar` | Tira o vendedor do mapa e devolve os itens |

- Gold das vendas vai direto para o **banco** do vendedor; coins vão para a conta.
- O servidor fica com **10%** de cada venda.
- Se você estiver online, recebe uma mensagem a cada venda. Se estiver offline, recebe um resumo quando logar.
- Itens com texto, tempo de uso (anéis ligados), action id ou containers com coisas dentro não podem ser vendidos.

**Para comprar:** chegue perto do vendedor, fale `hi` e depois `trade` (itens em gold) ou `coins` (itens em coins). Abre a janela de trade normal de NPC. O número entre parênteses no nome do item é o estoque. Em gold, dá para pagar com o dinheiro da mochila ou do banco.

**Coins:** são uma moeda do servidor, guardada na conta (vale para todos os personagens dela).
- `!coins` mostra quantas você tem.
- O God dá coins com `/coins Nome, 100` (com número negativo, tira).

Taxa, número máximo de itens por loja e preço máximo ficam em `data/lib/core/helblazer_loja.lua` (`HELBLAZER_LOJA`). As tabelas do banco (`player_shops`, `player_shop_items`, `player_shop_sales` e a coluna `coins` de `accounts`) são criadas sozinhas quando o servidor liga.

## Tasks, recompensa diária, autoloot e criatura do dia

Sistemas inspirados em outros servidores 8.60. Tudo fica configurável em `data/lib/core/helblazer_sistemas.lua`.

**Tasks (`!task`).** Mostra as tasks do seu level, com o progresso.
- `!task dragons` começa uma task. Só dá para ter uma por vez, e pode repetir quantas vezes quiser.
- O progresso aparece a cada 10 kills e nas 5 últimas.
- Ao terminar, você ganha experiência, gold (no banco) e coins.
- `!task cancelar` desiste da task.
- **Task diária:** `!task diaria` aceita uma task sorteada para você no dia (entre as mais altas do seu level). Ela vale 1,5x a recompensa normal, mais 5 coins, e muda à meia-noite.

| Task | Kills | Level | Recompensa |
|---|---|---|---|
| Trolls | 100 | 8 | 15k exp, 2k gold |
| Rotworms | 100 | 8 | 20k exp, 2k gold |
| Orcs | 150 | 15 | 60k exp, 5k gold, 1 coin |
| Amazons | 150 | 25 | 120k exp, 8k gold, 2 coins |
| Ghouls | 150 | 30 | 180k exp, 10k gold, 2 coins |
| Cyclops | 200 | 40 | 400k exp, 15k gold, 3 coins |
| Spiders | 150 | 60 | 900k exp, 25k gold, 5 coins |
| Dragons | 200 | 70 | 2kk exp, 40k gold, 8 coins |
| Vampires | 200 | 80 | 2,5kk exp, 40k gold, 8 coins |
| Demons | 100 | 130 | 8kk exp, 100k gold, 20 coins |

**Recompensa diária (`!diario`).** Uma vez por dia, com aviso no login quando está disponível. Dias seguidos aumentam o prêmio: 5k gold, 10k gold, 25 poções, 20k gold, 50 poções, 30k gold e, no 7º dia, 50k gold + 10 coins. Depois recomeça. Se passar um dia sem pegar, volta para o dia 1. As poções são mana potion para magos e paladins e health potion para knights.

**Autoloot (`!autoloot`).** Quando o monstro morre, os itens da sua lista saem do corpo e vão direto para a sua mochila.
- `!autoloot add dragon ham` e `!autoloot remove dragon ham` (nome em inglês, como aparece no jogo). Até 20 itens.
- `!autoloot gold` liga e desliga: as moedas do loot vão direto para o banco.
- `!autoloot limpar` esvazia a lista.
- Só vale para o dono do loot e se ele estiver a até 10 sqm do monstro. Se a mochila encher, o resto fica no corpo.

**Criatura do dia (`!boosted`).** Todo dia um monstro sorteado dá **+50% de experiência** e tem o **loot sorteado duas vezes**. É anunciado no login e para todos quando o dia vira.

## NPCs com a cara do FolgaOt

- **Falas padrão em português** para todos os NPCs (saudação, despedida, compra, venda, viagem). Eles também entendem `oi`/`ola`, `tchau`/`adeus` e, nas lojas, `loja`/`comprar`/`vender` além de `trade`.
- **Banco Folga:** todos os banqueiros falam português e aceitam `depositar`, `sacar`, `saldo`, `transferir` e `trocar` (além das palavras em inglês).
- **NPCs renomeados** (começando por Thais): Banqueiro Otavio, Banqueira Sueli, Guia Lucas, Arauto Tiberio, Rei Tiberio, Frei Quintino, Taverneiro Fredo, Ferreiro Samuel, Mercador Gorgonio, Armeiro Alessandro, Joalheiro Nabor, Mercador Haroldo, Mercador Iago, Mago Xavier, Fazendeiro Donato, Fazendeira Cheila, Alfaiate Adalberto, os guardas e os guardas reais.
- Para renomear mais NPCs: coloque-os em `tools/npcs_folgaot.json` (nome novo e falas) e rode `python3 tools/renomear_npcs.py`. Depois gere os spawns de novo com `tools/juntar_spawns_casas.py`, que usa a mesma lista.

## Montarias

Montarias de verdade, compradas com **FolgaCoins (FOC)**. Elas **só aparecem no OTClient** com a pasta `cliente/` deste repositório e o **pacote de sprites estendido** (veja `cliente/LEIAME.md`). Quem usa o Tibia 8.60 original continua jogando normalmente, só não vê as montarias.

| Comando | O que faz |
|---|---|
| `!montarias` | Mostra as suas montarias e quantos FOC você tem |
| `!montarias loja [pagina]` | Lista as 203 montarias à venda e o preço de cada uma |
| `!montaria comprar <nome>` | Compra com FOC (ex.: `!montaria comprar war bear`) |
| `!montar` | Monta ou desmonta (no OTClient também dá para usar **Ctrl+R** ou o menu do botão direito) |
| `/montaria Nome, Montaria` | (grupo God) dá uma montaria de presente |

- A montaria é escolhida na janela de roupa (*Set Outfit*) do OTClient. Montado, o jogador ganha velocidade extra.
- Preços (padrão 50 FOC, com alguns especiais) ficam em `data/scripts/helblazer/montarias.lua`. A lista de montarias fica em `data/XML/mounts.xml`.
- Como funciona: o mod `folgaot` faz o OTClient se identificar como "FolgaOt" (sistema 20) e liga o recurso de montaria. O servidor só manda os dados de montaria para esse cliente. Por isso o Tibia original e OTClients sem o mod não quebram.
- Para scripts: `player:addMount(id ou nome)`, `player:removeMount(...)`, `player:hasMount(...)`, `player:isMounted()`, `player:toggleMount(true/false)` e `Game.getMounts()`.

## Itens com raridade

Todo equipamento que cai de um monstro pode virar **Raro** (8%), **Épico** (2,5%) ou **Lendário** (0,5%):

| Raridade | Bônus |
|---|---|
| Raro | +1 armadura, +2 ataque, +1 defesa, +3% acerto |
| Épico | +2 armadura, +4 ataque, +2 defesa, +6% acerto |
| Lendário | +3 armadura, +6 ataque, +3 defesa, +10% acerto, +1 defesa extra |

- O nome do item mostra a raridade (ex.: `magic plate armor [Epico]`) e o look mostra os bônus. Os bônus valem de verdade no combate.
- Quem pegou o loot recebe um aviso e há fogos de artifício no corpo. Um item **Lendário** é anunciado para o servidor inteiro.
- Chances e bônus ficam em `data/scripts/helblazer/raridade.lua` (`HELBLAZER_RARIDADE`). Eventos podem aumentar as chances pelo `multiplicador`.
- Itens com raridade não entram na loja de jogador (`!loja`), que guarda só o tipo do item. Use o trade normal entre jogadores.

## Noite da Lua Vermelha

Quando a noite começa no jogo (uma vez por hora real), há **25% de chance** de ser uma Noite da Lua Vermelha. Até o amanhecer (uns 25 minutos reais):

- o céu fica **vermelho**;
- os monstros que nascem têm **30% mais vida**;
- **+50% de experiência** e o **triplo** de chance de itens com raridade;
- o boss **Senhor da Lua Vermelha** aparece numa hunt do `!tp` (o aviso diz qual). O loot dele sempre sai **Épico ou Lendário**, e cada jogador que causou dano ganha **10 FOC** (quem causou mais dano ganha mais 20).

O God liga e desliga o evento na hora com `/luavermelha`. Chances, bônus, recompensas e os lugares do boss ficam em `data/scripts/helblazer/lua_vermelha.lua` (`LUA_VERMELHA`).

## Store de FolgaCoins e LootFOC

**No OTClient FolgaOt:** clique no botão **Store** (moeda FOC dourada). A janela mostra o seu saldo de FOC e vende:

| Categoria | O que tem |
|---|---|
| VIP | 30 dias (30 FOC) e 90 dias (80 FOC) |
| Itens FolgaOt | LootFOC (450 FOC) |
| Serviços | XP Boost (+30% por 1 hora, 15 FOC), todas as bênçãos (15 FOC), teleporte para o templo (3 FOC) |
| Poções | pacotes de 100 (de 4 a 10 FOC) |
| Montarias | todas as montarias, separadas por letra |

**Mudar preços dentro do jogo (GM):**
- `/preco`: lista todas as ofertas com o preço atual (as mudadas aparecem com `*` e o preço padrão).
- `/preco VIP 30 dias, 25`: muda o preço. Vale na hora para todos: na Store e também no `!vip`, no `!store` (LootFOC) e no `!montaria comprar`. Quem está com a Store aberta recebe os preços novos sozinho.
- `/preco VIP 30 dias, padrao`: volta ao preço padrão.
- Serve para qualquer oferta: VIP, LootFOC, XP Boost, bênçãos, teleporte, poções e montarias (pelo nome da montaria). Se o nome bater com mais de uma oferta, o servidor pede o nome inteiro.
- Os preços ficam guardados no banco (tabela `folgaot_store_precos`) e continuam depois de reiniciar o servidor.

O botão **History** mostra as compras da conta e o botão de presente (moeda com bonequinho) dá FOC para outro personagem. As ofertas e os preços ficam em `data/scripts/helblazer/store_janela.lua`.

No cliente original 8.60, `!store` mostra o que se compra com FolgaCoins (FOC).

**LootFOC (450 FOC):** `!store comprar lootfoc`. É uma bolsa (jewelled backpack) que:
- **não pesa nada**, com o que tiver dentro;
- tem **1.017 espaços**: o Tibia 8.60 mostra no máximo 255 por bolsa, então ela vem com 3 páginas dentro ("LootFOC pagina 2/3/4", também sem peso) e o autoloot enche uma por vez; LootFOCs compradas antes ganham as páginas sozinhas (empilháveis cabem 100 por espaço);
- recebe os itens da lista do `!autoloot` (`!autoloot add <item>`). Quando ela enche, o autoloot volta a mandar para a mochila;
- abre como uma mochila normal. Para vender o loot, vá a um **NPC**: a janela de troca enxerga os itens dentro dela.

O peso zero e os 255 espaços são feitos no servidor (`LOOTFOC_ACTIONID` em `src/const.h`). Preço e aparência ficam em `data/scripts/helblazer/lootfoc.lua`.

## VIP (só com FolgaCoins)

O VIP é comprado com FOC e vale para **todos os personagens da conta**.

| Pacote | Preço |
|---|---|
| 30 dias | 30 FOC |
| 90 dias | 80 FOC |

Vantagens: entrada em **Rhyves**, a cidade VIP, e nas 6 hunts e 2 bosses VIP em volta dela (veja abaixo), +10% de experiência de monstros, +10% de chance de item com raridade e viagem de barco grátis.

- `!vip`: mostra seu VIP, as vantagens e os pacotes.
- `!vip comprar 30`: compra 30 dias (ou 90). Comprar com o VIP ativo soma os dias. Também dá para comprar pela janela Store do OTClient.
- `/vip Nome, 30`: (GM) dá dias de VIP para um jogador online.

**Como entrar:** só pelo portal do templo de Thais (andar de cima, entre as duas pedras azuis). Quem não é VIP volta do portal. Quando o VIP acaba, o jogador que estiver em Rhyves é levado para Thais (na hora, ou ao logar).

Preços, vantagens e a área da cidade ficam em `data/lib/core/helblazer_vip.lua`.

## Rhyves, a cidade VIP

Rhyves (cidade do mapa original, no oeste) é a cidade VIP. Ela não aparece nos barcos: só se entra pelo portal do templo de Thais. Quem não é VIP e chega a pé é levado para Thais.

| Lugar | O que tem |
|---|---|
| Templo | chegada do portal VIP (159, 387, 6) |
| Depot e banco | os de Rhyves, a oeste |
| Perto do templo | Sacerdotisa Celeste (bênçãos e cura), Alquimista Lia (poções), Mago Teodoro (runas, wands e rods), Armeiro Bruno (armas e armaduras) e a Guia Marina |
| Casas | as 50 casas de Rhyves passam a ser casas VIP (`!buyhouse` olhando para a porta) |

**Portais das hunts e dos bosses:** ficam espalhados em volta de Rhyves, em lugares escolhidos no jogo, e **também exigem VIP** (GM passa sempre). Na volta, o portal da hunt deixa o jogador ao lado do portal dela. No look, cada portal diz para qual hunt leva e o level. A lista das hunts está em `data/lib/core/helblazer_cavernas.lua`; as posições estão em `tools/vip_rhyves.py` (portais e NPCs) e em `data/scripts/helblazer/bosses.lua` (bosses).

**Hunts prontas** (cavernas de 4 andares, ligados por buraco para descer e escada para subir, com o portal de volta ao lado da chegada):

| Portal | Hunt | Level | Monstros | Onde fica o portal |
|---|---|---|---|---|
| 1 | Cave das Almas | 300+ | Flimsy, Mean e Freakish Lost Soul (mais Freakish nos andares de baixo) | caverna das múmias ao sul de Rhyves (115, 476, 11) |
| 2 | Cave das Medusas | 200+ | Medusa (com lagos e estátuas de aventureiros petrificados) | alto da montanha dos Cyclops (170, 481, 5) |
| 3 | Boquinhas da Felicidade | 350+ | Frazzlemaw, Silencer e Guzzlemaw (cave maior, rocha cinza de Roshamuul, uns 350 por andar) | casinha da ilha dos elfos (302, 449, 7) |
| 4 | Vem pra Melhor | 400+ | Retching Horror e Choking Fear (lama e poças de pântano, uns 420 por andar) | praia de areia branca (279, 416, 7) |
| 5 | Sou de Isave | 450+ | Manticore, Sphinx, Feral Sphinx e Lamassu (areia de Kilmaresh, uns 740 por andar) | caverna dos rotworms (213, 387, 9) |
| 6 | Vem ser Feliz | 200+ | Lumbering, Spiky e Menacing Carnivor (grama de Carnivora's Rocks, enorme: uns 1.170 por andar) | casinha na beira do lago (307, 338, 7) |
| 7 | Ninho das Cobras | 500+ | Cobra Scout, Cobra Assassin e Cobra Vizier (Cobra Bastion) | praça a leste do templo de Rhyves (177, 375, 7) |
| 8 | Fortaleza dos Falcoes | 550+ | Falcon Knight e Falcon Paladin | praça a leste do templo (181, 381, 7) |
| 9 | Templo das Asuras | 600+ | True Midnight Asura e True Dawnfire Asura | leste de Rhyves (193, 391, 7) |
| 10 | Forja do Ferumbras | 800+ | Brachiodemon, Infernal Phantom e Infernal Demon | norte do templo (169, 364, 7) |
| 11 | Guerra das Almas | 1000+ | Many Faces, Cloak of Terror, Branchy Crawler, Courage Leech, Turbulent Elemental e Bony Sea Devil (Soul War) | sul de Rhyves (166, 413, 7) |

As hunts são geradas pelo `tools/criar_hunts.py`. Cada uma tem o seu tema: piso com manchas, parede de terra ou de rocha de montanha, decoração junto às paredes e espalhada (teias, estalagmites, esqueletos, lápides, estátuas, árvores secas, palmeiras, obeliscos...), luzes espaçadas, lagos e pântanos com margem e uma pracinha iluminada na chegada. Para criar outra, acrescente um bloco na lista `HUNTS`, rode `python3 tools/criar_hunts.py` e comprima o mapa (`xz -T0 -6 -k -f data/world/forgotten.otbm`). O script também grava a chegada da hunt em `helblazer_cavernas.lua` e os spawns entre os marcadores `HUNT n`.

**Para GMs:** `/pos 159, 387, 6` leva ao templo de Rhyves (`/pos x, y, z` vai para qualquer posição; `/pos` sozinho mostra onde você está). Para mudar portais ou NPCs, edite `tools/vip_rhyves.py`, rode `python3 tools/vip_rhyves.py`, depois `python3 tools/criar_hunts.py` e comprima o mapa.

## Bosses com sala e baú de recompensa

Os bosses ficam **em volta de Rhyves** (portais VIP) e **ao lado do templo das cidades do Tibia atual** (sem VIP), cada um com sala exclusiva:

| Boss | Cidade | Level | Portal |
|---|---|---|---|
| Cavaleiro Caído | perto de Rhyves | 100+ | caverna ao sul (158, 488, 13) |
| Capitão Maré Negra | perto de Rhyves | 80+ | pontinha de areia a leste (241, 371, 7) |
| Glooth Fairy | Rathleton | 200+ | ao lado do templo (33597, 31899, 6) — equipamentos glooth |
| Lisa | Krailos | 200+ | ao lado do templo (33660, 31665, 8) — mino e depth |
| Bragrumol | Issavi | 300+ | ao lado do templo (33923, 31476, 5) — cobra |
| Faceless Bane | Roshamuul | 300+ | ao lado do templo (33515, 32362, 6) — ornate e dream |
| Grand Master Oberon | Gray Beach | 350+ | ao lado do templo (33447, 31326, 9) — falcon |
| Drume | Bounac | 250+ | perto do templo (32425, 32448, 7) — lion |
| Scarlett Etzel | Cobra Bastion | 250+ | perto do templo (33399, 32651, 7) — cobra |
| Deathstrike | Farmine | 300+ | perto do templo (33026, 31524, 11) — crystalline e mycological |
| Maxxenius | Feyrist | 400+ | perto do templo (33488, 32222, 7) — plasma, ornate locket, abyss hammer (30 min) |
| The Baron from Below | Gnomprona | 400+ | perto do templo (33515, 32856, 14) — calopteryx, badger, gnome, depth (30 min) |

Os 10 bosses do Tibia atual vêm do Canary (ataques e loot originais, menos as mecânicas especiais que só existem lá), têm 20 minutos e o baú pode trazer **equipamentos do Tibia atual** (40% de chance, Épico ou Lendário).

- **Até 5 jogadores juntos:** o líder do grupo pisa no portal e leva os membros que estiverem perto (até 6 pisos). Sozinho também pode. Todos precisam ter o level e o VIP.
- **Na sala:** o boss aparece em 5 segundos e o grupo tem 15 minutos para matar. O portal no canto da sala serve para fugir. Uma sala atende um grupo por vez; quando todo mundo sai ou morre, ela libera.
- **Baú de recompensa:** quando o boss morre, aparece um baú. Cada participante abre uma vez e recebe uma bolsa com crystal coins, poções, gemas, FOC e 35% de chance de um equipamento Épico ou Lendário. A sala fecha 3 minutos depois.
- **Tempo de espera:** 20 horas por personagem para enfrentar o mesmo boss de novo, contadas da entrada.
- `!bosses`: mostra os bosses, se a sala está livre e quanto falta do seu tempo de espera.

As salas são criadas pelo servidor ao ligar, numa área vazia do mapa, então não foi preciso editar o mapa. Recompensas, levels e tempos ficam em `data/scripts/helblazer/bosses.lua`.

## Cidades do Tibia atual (Canary)

Algumas cidades novas vêm do mapa do [Canary/OTServBR](https://github.com/opentibiabr/canary). O nosso cliente já desenha
os itens delas; o servidor passou a conhecê-los com `tools/estender_itens.py` (cria no `items.otb`/`items.xml` todo item
do cliente que faltava: id do servidor = id do cliente + 20000, nome e atributos do `items.xml` do Canary).

- **Rathleton** (cidade 24, templo 33594,31899,6): 18 casas, depot, Marinheiro Folga no navio (33641,31957,6),
  sacerdotisa, alquimista, mago, armeiro e banqueiro.
- **Krailos** (cidade 25, templo 33657,31665,8): Marinheiro no porto (33491,31710,6), sacerdotisa, alquimista, banqueiro, armeiro.
- **Issavi** (cidade 26, templo 33921,31477,5): 9 casas, Marinheiro (33902,31462,6), sacerdotisa, banqueiro, alquimista, mago, armeiro.
- **Roshamuul** (cidade 27, templo 33513,32363,6): 2 casas, Marinheiro (33494,32568,7), sacerdotisa, alquimista, banqueiro.
  A área inclui Feyrist (noroeste).
- **Gray Beach** (cidade 28, templo 33447,31323,9): 1 casa, Marinheiro ao lado do templo, sacerdotisa.
- **O resto do mapa do Canary** também veio (`tools/importar_mapa_todo.py`): 6,4 milhões de pisos em todo lugar onde o
  nosso mapa não tinha nada (áreas e quests novas, ilhas, subsolos). Nada do nosso mapa foi apagado.
  Cidades novas: **Farmine** (29), **Cobra Bastion** (30), **Bounac** (31), **Feyrist** (32) e **Gnomprona** (33), cada uma
  com Marinheiro Folga ao lado do templo. Marapur, Candia, Silvertides e Moonfall não vieram (o nosso cliente não desenha o chão delas).
  Depots e casas do Canary em cidades que já temos (Thais, Venore...) ficam ligados à nossa cidade de mesmo nome.
- **Monstros e NPCs de loja do mapa todo:** ~500 monstros convertidos e ~37 mil spawns (só nos pisos que vieram do Canary),
  e 49 NPCs de loja do Canary (diga {trade}) nas áreas novas.
- **Memória:** com o mapa inteiro o servidor usa uns **5 GB de RAM** e leva uns 8 s para carregar o mapa. No WSL, garanta
  memória suficiente (arquivo `.wslconfig` do Windows, `memory=8GB` ou mais).
- Todas entram na lista do Marinheiro Folga (`data/lib/core/helblazer_viagens.lua`).
- Tudo de uma vez: `tools/cidades_canary.sh <otservbr.otbm> <pasta do canary> <Tibia.dat do cliente>`.
- Pisos cujo chão o nosso cliente não desenha (áreas mais novas que o cliente, no fundo de Issavi e em volta de Roshamuul) ficam de fora.
- Para trazer outra: `python3 tools/importar_cidade.py <otservbr.otbm> <pasta do canary> --nome X --cidade N
  --canary-cidade M --area x0 y0 x1 y1 --npc "Nome@x,y,z"` (só copia pisos que o nosso mapa não tem).
- **Monstros do Canary:** `tools/importar_monstros.py` converte os monstros que aparecem nessas cidades (172 novos, em
  `data/scripts/monsters/canary/`, loot e corpo com ids do nosso servidor) e põe os ~9.000 spawns deles (marcadores
  `MONSTROS CANARY` no forgotten-spawn.xml). Os bichos das 6 hunts VIP também são os do Canary agora (ataques, loot e
  aparência originais) e cada hunt ganhou os parceiros de sempre (lista acima). 33 monstros ficaram de fora porque
  o nosso cliente não tem a aparência deles (Inferniarchs, Carnivostrich, Boar Man, doces...).
- **Equipamentos do Tibia atual:** os itens novos vêm com slot, level e vocação do Canary (ex.: falcon plate = level 300, knight) e os bônus de skill/proteção funcionam ao equipar (`data/scripts/movements/folgaot_itens_novos.lua`, gerado pelo `estender_itens.py`). Varinhas e cajados novos atacam com o dano, a mana, o level e a vocação do Canary (`data/scripts/weapons/folgaot_varinhas_novas.lua`, também gerado).
- Os equipamentos do Tibia atual não são vendidos na store: saem nos baús dos bosses e no loot dos monstros.
- **Portas do Tibia atual:** `tools/gerar_portas_canary.py <canary>` traduz as tabelas de portas do Canary (comuns, com chave, de quest e de nível) para `data/lib/core/helblazer_portas_canary.lua`; o `data/scripts/actions/others/doors.lua` abre/fecha essas portas (chave tranca/destranca) e `data/scripts/movements/portas_canary.lua` fecha as de quest/nível quando o jogador sai.
- Os NPCs, quests e action/unique ids do Canary não vêm junto (scripts diferentes); portais que levam para fora da área são tirados.

## Preços da store pela planilha

Os preços padrão da store vêm de `docs/store_precos_folgaot.xlsx` (aba Store: coluna "Preço novo" se preenchida,
senão "Preço atual"). Depois de mudar a planilha: `python3 tools/aplicar_precos.py docs/store_precos_folgaot.xlsx`
(gera `data/lib/core/helblazer_precos.lua`) e reinicie o servidor. O `/preco` no jogo continua valendo por cima.

**Autoloot só com VIP:** `!autoloot add <item>` monta a lista e, ao matar, os itens da lista saem do corpo e caem na LootFOC (sem LootFOC, na mochila). Sem VIP ativo os comandos não funcionam e o loot fica no corpo (a equipe passa).

**Montarias só com VIP:** quem comprou continua dono da montaria, mas só consegue montar com o VIP ativo
(a equipe passa). Quando o VIP acaba, o jogador é desmontado sozinho.

## Invasões, boss do dia e eventos da semana

- **Invasões** (`data/scripts/helblazer/invasoes.lua`): a cada 2 a 4 horas (sorteado) uma horda ataca uma cidade (orcs,
  minotauros, piratas, bárbaros, ciclopes, mortos-vivos, dragões, gelo eterno ou legião infernal): aviso para o servidor,
  3 ondas em volta do templo (fora da protection zone, uma a cada 3 minutos) e o chefe no fim. Quem bater no chefe divide
  10 FOC. O que sobrar some em 30 minutos. GM: `/invasao [cidade]` e `/invasao parar`; jogadores: `!invasao`.
- **Boss do dia**: um dos 12 bosses é sorteado por dia; no baú dele o FOC vem em dobro, os itens são sorteados duas vezes e
  há uma segunda chance de equipamento. Aparece no anúncio da Criatura do dia (`!boosted`) e no `!bosses`.
- **Eventos da semana** (`data/scripts/helblazer/eventos_semana.lua`): sábado e domingo XP em dobro, quarta loot em dobro,
  sexta skills 2x. Avisa no login e na virada do dia; `!eventos` mostra a semana.

## Bestiário e Charms

Cada monstro morto conta para todos que causaram dano nele (tabela `folgaot_bestiario`). Etapas: 10% das mortes mostra
vida, experiência e velocidade; 50% mostra resistências e loot; 100% completa e dá pontos de charm (até 99 de exp: 250
mortes e 15 pontos; até 999: 500 e 25; até 4.999: 1.000 e 50; 5.000+: 2.500 e 100). Bosses não contam.
Charms (desbloqueados com pontos e colocados num monstro com bestiário completo, um por monstro): Ferida, Chama, Veneno,
Gelo, Choque, Maldição e Divino (10% de chance de causar 5% da vida máxima do monstro no elemento), Esquiva (10% de não
levar o golpe), Adrenalina (10% de correr mais ao levar golpe), Golpe Baixo (8% de crítico +50%) e Estripar (20% de loot
dobrado). Janela no OTClient FolgaOt (botão Bestiário no painel; mod `cliente/mods/folgaot_bestiario`, opcode 205).
Aviso de progresso na tela a cada 10% das mortes (`!bestiario avisos off` desliga). Comandos: `!bestiario [monstro]`, `!charms`, `!charm desbloquear|usar|tirar`. Script: `data/scripts/helblazer/bestiario.lua`.

## Bosstiary

Como no Tibia atual (`data/scripts/helblazer/bosstiario.lua`): cada boss morto conta para todos que bateram nele.
Classes (lista em `data/lib/core/helblazer_bosstiario.lua`, gerada por `python3 tools/gerar_bosstiario.py <canary>` com os
bosses do Canary que existem no servidor, mais os bosses das salas do FolgaOt):
- **Bane**: 25 / 100 / 300 mortes = 5 / 15 / 30 pontos (Prowess, Expertise, Mastery);
- **Archfoe**: 5 / 20 / 60 mortes = 10 / 30 / 60 pontos;
- **Nemesis**: 1 / 3 / 5 mortes = 10 / 30 / 60 pontos.
O Boss do dia conta 2 mortes. Cada 100 pontos de boss dão +1% (até 50%) de chance de o boss dropar o loot duas vezes.
Bosses saem do Bestiário (não contam lá). Aba **Bosses** na janela do Bestiário do cliente; comando `!bosstiary [boss]`.
Tabela `folgaot_bosstiario` (criada sozinha).

## Consertar bugs visuais do mapa pelo jogo (GM)

`data/scripts/helblazer/mapa_gm.lua`: `/itens` mostra os itens do piso à frente e do seu piso (id e nome);
`/tiraritem <id>` tira o item do piso à frente (ou do seu); `/tiraritem <id> <raio>` tira esse item num raio (até 10) no
mesmo andar. `/escada` (olhando para uma escada, rampa, buraco ou alçapão) diz para onde ela leva e por que não deixa passar (sem piso no destino, destino bloqueado e por qual item, alguém parado); cada uso fica em `data/logs/escadas.txt`. Reconhece ladders e aponta escada no piso vizinho. Ladders do Tibia atual (e 8599/10035 do 8.60) sobem com um clique: `data/scripts/helblazer/escadas_novas.lua`. Cada remoção é anotada em `data/world/forgotten-remover.txt` (x,y,z,id; fora do git, então a atualização não
apaga) e refeita toda vez que o servidor liga. Serve para peças de parede/montanha do Tibia atual que ficaram soltas no mapa
e aparecem como "sombras".

## Analisador de hunt

O OTClient já traz os analisadores do Tibia atual (botão Analisadores: Hunting, Loot, Supply, Impact, Input, XP e Party
Hunt), mas no 8.60 só o de XP recebia dados. Agora o servidor (`data/scripts/helblazer/analisador.lua`, opcode 209) manda
dano causado e recebido (com elemento e monstro), cura, monstros mortos, loot (com o preço do Mercador de Loot), poções,
runas e munição gastas (preço de NPC; contados quando somem do inventário fora de área protegida) e o Party Hunt (loot,
gastos, dano e cura de cada membro; o botão de zerar funciona para o líder). O mod `cliente/mods/folgaot_analisador`
repassa tudo para os analisadores do cliente. Precisa do `./publicar-cliente.sh`.

## Assistente (no lugar do bot)

Janela própria do OTClient FolgaOt (botão Assistente no painel ou Ctrl+J; mod `cliente/mods/folgaot_assistente`), no
estilo de tabela: abas **Cura** (magias e poções com condição HP%/MP%, "só se" e prioridade), **Combate** (magias e
runas no alvo: tem alvo, monstros perto, vida do alvo), **Suporte** (haste, magic shield, a cada N segundos), **Equipamento**
(anel e amuleto por condição), **Cavebot** (grava pontos, anda entre eles e ataca os monstros perto; ou **auto explore**: sem
pontos, anda sozinho pelos lugares da cave que ainda não visitou, dentro de um raio a partir de onde foi ligado, mata o que
achar e roda a cave de novo; ignora monstro que não dá para alcançar; não troca de andar; o loot fica com o
`!autoloot` do servidor) **Amigos** (curar amigo pelo nome: magia com `%s` no lugar do nome, ex. `exura sio "%s"`, runa ou poção no amigo, com % de vida) e **Outros** (anti-ocioso, comer, alarme de jogador na tela, pausar o cavebot com jogador estranho, alarme de vida baixa, seguir jogador e fazer runa com mana a partir de X%). Cada aba liga/desliga sozinha e há um ON/OFF geral. As regras
ficam salvas por personagem (`g_settings`, nó `folgaot_assistente`). Itens usam o id do cliente (ex.: 239 great health
potion, 238 great mana potion). O FolgaBot continua no cliente (botão Bot), mas vem desligado e fechado
(`montar-cliente.sh`, marcador `folgaot3`), para os dois não agirem ao mesmo tempo.

## Tickets de suporte

O jogador fala com a staff sem sair do jogo: botão **Suporte** do OTClient FolgaOt (mod `cliente/mods/folgaot_ticket`,
opcode 207), `!ticket <mensagem>` e `!tickets` pelo chat, ou a página **Suporte** do site (menu Conta). Tudo usa as
mesmas tabelas (`folgaot_tickets` e `folgaot_ticket_msgs`, criadas pelo servidor ao ligar). Até 3 chamados abertos por
conta e 1 minuto entre chamados novos. A staff (personagem de grupo com acesso no jogo; no site, conta de tipo 3+ ou admin
do MyAAC) vê todos os chamados abertos, responde e fecha. Quem está online recebe aviso na hora; quem estava fora é avisado
ao entrar. Script: `data/scripts/helblazer/tickets.lua`; site: `site/templates/folgaot/pages/suporte.php`.

## Leilão de casas (site)

Página **Comunidade > Leilão de casas** (`site/templates/folgaot/pages/leilao.php`): o jogador escolhe uma casa livre e dá
o lance com um personagem da conta, usando o dinheiro do **banco**. O 1º lance abre o leilão por 24 horas; lance nos
últimos 10 minutos estica para 10 minutos. Lance mínimo: o preço da casa (metros × `housePriceEachSQM`) e depois 5% acima
do lance atual. O personagem não pode ter casa nem estar ganhando outro leilão. O servidor
(`data/scripts/helblazer/leilao_casas.lua`) fecha o leilão: cobra do banco do vencedor (online ou offline) e entrega a casa;
sem dinheiro, cancela. Usa as colunas `bid`, `bid_end`, `last_bid` e `highest_bidder` da tabela `houses`. Casa em leilão não
pode ser comprada com `!buyhouse`. No jogo: `!leilao`.

## Guerras de guild (site)

Página **Comunidade > Guerras de guild** (`site/templates/folgaot/pages/guerras.php`): o líder declara guerra contra outra
guild (limite de 10 a 500 mortes e prazo de 1 a 30 dias); o líder da outra guild aceita ou recusa ali (o convite vale 3 dias).
Placar das guerras em andamento, últimas guerras e a lista de mortes de cada uma. O servidor
(`data/scripts/helblazer/guerras_guild.lua`) começa a guerra na hora para quem está online (método `Player:reloadWarList()`,
acrescentado no C++: **precisa do `./install.sh`**), avisa as guilds a cada morte com o placar e termina no limite de mortes
ou no prazo, anunciando o vencedor. Na guerra, os membros das duas guilds se atacam sem skull. As mortes são gravadas pelo
`playerdeath.lua` do TFS (`guildwar_kills`). No jogo: `!guerra`.

## Nível de guild e City War

- **Nível de guild** (`data/scripts/helblazer/guild_level.lua`): cada monstro morto dá pontos para a guild de quem bateu
  (experiência do monstro / 50, uma vez por guild). A guild sobe do nível 1 ao 10 (1.000, 3.000, 7.000 ... 200.000 pontos) e
  cada nível dá +1% de experiência para todos os membros (até +9%). `!guild` mostra; ranking na página Guerras de guild.
- **City War** (`data/scripts/helblazer/city_war.lua`): na página Guerras de guild, o líder escolhe o tipo "City War"
  (5 a 100 mortes, 10 a 60 minutos) e o líder da outra guild aceita. Os membros entram na arena com `!citywar` (sem
  battle; guild que declarou no lado oeste) e saem com `!citywar sair`. Na arena ninguém morre de verdade: quem cai volta
  com a vida cheia para o seu lado e a morte conta no placar. Fora da arena as duas guilds não podem se atacar por causa
  dela. No fim (limite de mortes ou tempo) todos voltam para o templo. Uma City War por vez; a arena é criada ao ligar
  (x 1400 a 1432, y 1000 a 1022, andar 7). O evento `onTargetCombat` foi ligado no `data/events/events.xml` para isso.

## Forja (encantamento elemental)

Forja na cidade VIP, ao lado do santuário de imbuement (o servidor cria ao ligar). Com a arma equipada, o jogador escolhe
um elemento (fogo, gelo, terra, energia, morte, sagrado) e o nível: **Menor** +5% (100.000 gold), **Maior** +10%
(300.000 gold + 5 gemas do elemento) ou **Mítico** +15% (500.000 gold + 15 gemas + 10 FOC). Gemas: small ruby, sapphire,
emerald, amethyst, topaz e diamond. Cada golpe da arma causa esse dano extra do elemento em monstros e jogadores por 24
horas, que só correm com a arma equipada, em combate e fora de área protegida. Encantar de novo troca o encantamento.
Janela no OTClient FolgaOt ao usar a forja (mod `cliente/mods/folgaot_forja`, opcode 208); `!forja <elemento> <nível>`
em outro cliente. Script: `data/scripts/helblazer/forja.lua` (atributo "forja" no item).

Observação sobre `onHealthChange`: quando uma criatura tem vários eventos de dano, o servidor passa o dano positivo só
para o primeiro; os seguintes recebem o valor negativo (`creatureevent.cpp` inverte o sinal depois de cada evento). Todos
os nossos eventos começam com `math.abs` no dano (o servidor aceita qualquer sinal no retorno).

## Prey

Três espaços de prey (o 3º só para VIP). Em cada um o jogador escolhe 1 de 9 monstros sorteados e ganha por 2 horas um
bônus contra ele: dano, defesa, experiência ou loot, de 8% a 40% (1 a 10 estrelas). Lista nova grátis a cada 20 horas
(antes disso custa level x 150 gold). Coringas de prey (Store: 5 por 5 FOC): 1 troca o bônus mantendo o monstro, 5
escolhem qualquer monstro. Janela no OTClient FolgaOt (botão Prey no painel; mod `cliente/mods/folgaot_prey`, opcode 206).
Comandos: `!prey`, `!prey escolher|lista|bonus|monstro`. Script: `data/scripts/helblazer/prey.lua` (tabela `folgaot_prey`).

## Store: ofertas trazidas do Canary

`python3 tools/gerar_store_canary.py <canary> <Tibia.dat> <Tibia.spr>` lê o catálogo da Store do Canary e grava
`data/lib/core/helblazer_store_canary.lua` só com o que o nosso cliente desenha (preço em FOC = Tibia Coins / 3), e põe os
outfits no `data/XML/outfits.xml` (marcadores STORE CANARY). Categorias novas na Store (`store_janela.lua`):
- **Poções** (22, em 100 e 250) e **Runas** (26; 250 cargas = 3 runas, o 8.60 leva até 100 por runa);
- **Casa**: decorações (195) e móveis (90), divididos por letras, e upgrades (caixa de correio, santuário de imbuement,
  santuário de recompensa diária; sem bonecos e armas de exercício). Vêm num kit: usando o kit dentro da sua casa, o móvel é montado no piso à frente;
  `!embrulhar` guarda de novo (`data/scripts/helblazer/kits_casa.lua`);
- **Outfits** completos (51, com os 2 addons, para os dois sexos);
- **Utilidades**: Gold Converter, espaço de prey permanente (sem VIP), troca de sexo e troca de nome (`!nome`, `troca_nome.lua`).
- **Casks e kegs** (em Casa): montados na casa, enchem os frascos vazios da mochila com a poção deles (cask 1.000 cargas,
  keg 500; as cargas ficam no item e voltam para o kit ao embrulhar);
- **Camas** (em Casa, 9): o kit monta as 2 metades (o piso da frente e o seguinte) e funcionam como cama de casa.
- **Hirelings**: o contrato (50 FOC) vem num kit; usado dentro da sua casa (só o dono), o Hireling aparece no piso à frente
  (até 2 por casa). Habilidades (84 FOC cada, valem para todos os hirelings do personagem): **banqueiro** (depositar, sacar,
  saldo), **vendedor** (trade com poções, runas e comida; compra frascos vazios) e **cozinheiro** (`refeicao` uma vez por dia:
  vida e mana cheias, regeneração por 1 hora e 10 presuntos). `!hireling recolher` (olhando para ele) devolve o contrato.
  Ficam nas tabelas `folgaot_hirelings`/`folgaot_hireling_skills` (criadas sozinhas) e voltam quando o servidor liga, se a casa
  ainda for do mesmo dono (`data/scripts/helblazer/hirelings.lua`, NPC `data/npc/Hireling.xml`).
Móveis fixos (cama, cask, caixa de correio...) não saem por `item:remove()`; o `!embrulhar` transforma numa moeda e tira.
As montarias da Store já eram todas as que o cliente desenha. Observação: a janela de outfits do 8.60 mostra até 50 outfits.

## Quest do FolgaOt: A Lenda de Rhyves

Quest própria da cidade VIP. O **Anciao Rhyvaldo** (criado pelo servidor ao lado da Guia Marina, em Rhyves) conta a
lenda: (1) derrotar 200 monstros nas hunts VIP; (2) achar os 3 braseiros antigos perto dos portais das hunts da ilha dos
elfos, do lago e da caverna dos rotworms (o console mostra onde ficaram); (3) derrotar os guardiões, o Cavaleiro Caído e o
Capitão Maré Negra (os bosses VIP); (4) voltar ao ancião: 20 FOC, 1.000.000 de experiência e um equipamento Lendário,
com anúncio para o servidor. Só para VIP. Etapas no quest log (`data/XML/quests_folgaot.xml`, que o
`tools/gerar_quest_log.py` junta no `quests.xml`) e em `!lenda`. Script: `data/scripts/helblazer/lenda_rhyves.lua`;
NPC: `data/npc/Anciao Rhyvaldo.xml` (o NPC só marca o pedido no storage 47205; storages 47200 a 47205).

## Quests das cidades do FolgaOt (Trekolt, Varak e Saund)

`data/scripts/helblazer/quests_cidades.lua` (tabela `QUESTS_CIDADES`, fácil de acrescentar quests): cada quest tem um NPC
criado pelo servidor perto do templo (NPC genérico `data/npc/scripts/quest_cidade.lua`, parâmetro `quest_storage`) e etapas
dos tipos **matar** (N monstros), **marcos** (objetos criados pelo servidor nas hunts, que o jogador usa), **entregar**
(itens para o NPC) e **boss** (altar perto da hunt que chama o boss da quest; conta para todos que bateram). Depois o
altar continua chamando o boss para quem já passou dessa etapa, uma vez a cada 20 horas.
- **O Rei dos Trolls** (Trekolt, Velho Brunor, nível 8): 40 trolls, 3 totens de ossos nas cavernas a oeste, boss
  **Gruk o Rei Troll**. Recompensa: 2 FOC, 60.000 de exp, 10.000 gold, dwarven shield e poções.
- **A Horda de Varak** (Varak, Capita Hilde, nível 30): 80 orcs, 3 totens de guerra nos acampamentos, 3 orcish axe, boss
  **Chefe Gorzag**. Recompensa: 3 FOC, 250.000 de exp, 30.000 gold, warrior helmet e poções.
- **O Ninho de Saund** (Saund, Cacadora Ysolde, nível 60): 50 dragões, 10 dragon ham, 3 selos do ninho nas montanhas,
  boss **Vermithrax**. Recompensa: 5 FOC, 900.000 de exp, 80.000 gold, um equipamento Épico e poções.
Bosses novos em `data/scripts/monsters/folgaot/` (entram no Bosstiary como Archfoe). Storages 47280 a 47294; action ids 47975
(marcos) e 47976 (altares). Etapas no quest log (`data/XML/quests_folgaot.xml`). `!quests` mostra o andamento de todas.

## NPCs do Canary (Tibia atual)

`tools/converter_npcs_canary.py <canary> <Tibia.dat>` traz os NPCs do Canary que não temos e cujo lugar existe no nosso mapa
(409 hoje: lojas, quests, guardas, moradores das cidades novas). Cada um vira `data/npc/<Nome>.xml` +
`data/npc/scripts/canary/<arquivo>.lua` e entra no `forgotten-spawn.xml` (marcadores `NPCS CANARY`). O script original
roda pela camada `data/npc/lib/canary_compat.lua`: a biblioteca de NPC do Canary (`data/npc/lib/canary/`) fica num
ambiente próprio (os nossos NPCs continuam com a biblioteca deles) e as funções do Canary que o TFS 1.5 não tem são
imitadas (interação com vários jogadores, `Game.createNpcType`, loja do `npcConfig.shop` na janela de trade, `\z` do Lua 5.2...).
Storage do Canary vira o mesmo número das quests portadas (QS) ou um número novo a partir de 62000
(`tools/npcs_canary_storages.json`, estável entre conversões); ids de item do cliente viram ids do servidor.
Ficam de fora os que dependem de coisas que não temos (lista `PULAR` no conversor) e os que repetem um NPC nosso (os nossos foram renomeados para português: NPC do Canary a até 3 sqm de um nosso é o mesmo). Exceção: NPC de quest portada (usa as mesmas storages dos scripts da quest) substitui o nosso naquele lugar, senão a quest não reconhece o que o jogador fez (ex.: The Queen of the Banshees).

## Quests (baús do Tibia atual)

Os baús de quest do Tibia atual (Annihilator, Demon Helmet, Queen of the Banshees, Pits of Inferno, Behemoth, Secret Library,
Barbarian Arena, Paradox Tower e mais 120 quests, 345 baús) vêm da tabela do Canary: `tools/gerar_baus_quest.py <canary>`
gera `data/lib/core/helblazer_baus.lua` (posição, recompensa com os ids do nosso servidor, storage 49000+). Ao ligar,
`data/scripts/helblazer/baus_quest.lua` põe o action id 47990 nos baús (e cria o baú se o mapa não tiver um ali). Cada
personagem pega cada recompensa uma vez; baús da mesma quest com o mesmo storage são "escolha um"; os da Secret Library
voltam em 24 horas. Chaves saem com o número da porta. Alavanca do Annihilator: 4 jogadores level 100+ nos pisos ao lado,
6 demons na sala. Portas de quest e de level do mapa do Canary (sem action id no mapa) abrem para todos
(`data/scripts/actions/others/doors.lua`). `!quests` mostra o que o jogador já abriu. Os baús das nossas ilhas
(Rhyves, Saund, Varak, Oken, Jorvik) continuam no sistema antigo (`data/actions/scripts/quests/quests.lua`).

**Mecânicas portadas do Canary** (Paradox Tower, Queen of the Banshees, Inquisition, Pits of Inferno, Demon Helmet, Desert Dungeon, Draconia, Thais Lighthouse, Ancient Tombs, Dreamer's Challenge, Demon Oak, Koshei, Beregar, Raging Mage Tower, Secret Library, Great Dragon Hunt, Elemental Spheres, Barbarian Test, Thieves Guild e, com os bosses do Tibia atual, Ferumbras Ascension, Heart of Destruction, Cults of Tibia, Dream Courts, Forgotten Knowledge, Grave Danger, Dangerous Depth, Feaster of Souls, Kilmaresh, The First Dragon, Wrath of the Emperor, Lion's Rock, Svargrond Arena, Cursed Crystal e Order of the Lion; a lista fica em `QUESTS` no portador; Soul War, Cradle of Monsters e Rotten Blood ficaram de fora porque dependem de zonas/KV do Canary ou de bosses sem desenho no nosso cliente):
`python3 tools/portar_quests_canary.py <canary>` copia os scripts das quests para `data/scripts/quests_canary/`
convertendo ids de item (cliente → servidor), storages (`QS[...]`, 49400+) e unique/action ids. No Canary esses ids são
postos por tabela ao ligar; aqui cada um vira um action id nosso (48700+) colocado no item da mesma posição
(`data/scripts/lib/quests_canary.lua` e `quests_canary_dados.lua`; o console mostra quantos pontos foram ligados e quais
objetos do Canary não existem no nosso mapa). Ajustes à mão ficam em `AJUSTES` no portador; pré-requisitos de conversa
com NPC que não temos (Henricus na Inquisition, burocratas do Pumin) ficam liberados. A POI do mapa 8.60 tem as 15
alavancas em outro lugar, então `data/scripts/quests_canary/ajustes_folgaot.lua` põe um portal no andar 12
(32801, 32330) para o andar dos tronos e do tesouro (level 80+). Os baús da Inquisition dão os addons de Demon Hunter. Alavancas de boss do Canary (`BossLever`) têm versão própria em `quests_canary.lua` (grupo nos pisos, level,
espera de 20 h no storage 47100+, 30 min para matar); os eventos de morte dos bosses (monster.events do Canary) são
ligados no nascimento do monstro (`QC_EVENTOS`, `registrar_eventos.lua`). Os 39 bosses dessas alavancas que o nosso servidor não tinha foram importados do Canary (`tools/importar_monstros.py --monstro`). Storages novos das quests portadas usam 49400-49599 e 52000-59999. Storages já usados mantêm o número quando
o portador roda de novo.

**Quest log**: `python3 tools/gerar_quest_log.py` gera `data/XML/quests.xml` (132 quests; cada recompensa é uma missão,
mais os selos da Banshee, os tronos da POI e as salas da Inquisition) e `data/lib/core/helblazer_quest_log.lua`
(storage 49600+ que faz a quest aparecer quando o jogador abre o primeiro baú).

## Hazard (Jardins Primais)

A área dos Jardins Primais (Gnomprona Gardens do Tibia atual, x 33502–33796, y 32740–32996, andares 13 a 15) tem o
sistema de hazard do Canary. Acesso: portal VIP em Rhyves (sala do portal da hunt 8, level 300+; o servidor cria o portal
ao ligar) ou barco de Gnomprona; no saguão tem o portal de volta para Rhyves. Nível de hazard 0 a 12 (começa no 1):
por nível, os monstros dão +2% de dano, 7,5% de chance de crítico e 0,85% de esquiva; o jogador ganha +3,5% de XP e 4%
de chance de loot extra. Ao matar, chance de ovo primal (pise logo; se demorar explode, e se ninguém pisar nasce um
Fungosaurus) e, raramente, o Plunder Patriarch. Em grupo vale o menor nível dos membros na área.
Para subir o nível máximo: derrotar o boss **The Primal Menace** (portal no saguão de Gnomprona, sala igual à dos outros
bosses) jogando no nível máximo; na luta ele chama feras primais que viram Fungosaurus.
**Tibia 15 (dezembro/2026):** com os gráficos do Tibia 15 vieram as áreas do Canary que antes ficavam de fora por falta de
desenho: `tools/estender_itens15.py` pôs no servidor os 4.185 itens do Tibia 15 usados no mapa do Canary (marcações tiradas do
appearances; cliente até 45535 = +20000, acima = −30000), o `importar_mapa_todo.py` trouxe mais 312.814 pisos (Marapur, Candia,
Silvertides, Moonfall e as áreas de caça novas) e o `importar_monstros.py --so-novos --bloco "MONSTROS CANARY 3"` trouxe 49
monstros (Inferniarchs, Boar Man, Crape Man, Rhindeer, Carnivostrich, Mega Dragon, Darklight...) com 3.623 spawns.
A cidade 24 (Rathleton), que tinha casas mas não estava no mapa, voltou. Hunts novas no `!tp` (e no guia de hunts do site, `tools/gerar_guia_hunts.py`): iksupan (60), candia (150), rhindeers
(250), sineaters (300), wardragons (300), marapur (350), inferniarchs (400), carcacas (650), fungos (650), darklight (700) e pilares (700).
NPCs das áreas novas: `tools/converter_npcs_canary.py` (aceita a pasta
data/things/1525) trouxe 27 NPCs (spawns no bloco "NPCS CANARY 2"). Atenção: rodar o conversor de novo refaz todos os NPCs
já convertidos e desfaz ajustes feitos à mão (Captain Haba, Aurita...): guarde só os arquivos novos, como foi feito aqui.

Comandos: `!hazard`, `!hazard <nível>`. Script: `data/scripts/helblazer/hazard.lua`.

Com os gráficos do Tibia 15 os monstros do Canary usam a aparência original (os primais, Naga, Makara, Doctor Marrow...;
antes usavam uma parecida), e os que não tinham corpo desenhável ganharam um
corpo do 8.60 da mesma raça (`CORPO_PADRAO`); sem corpo, o monstro não dava loot.

## Imbuements

Santuário de imbuement na **cidade VIP** (Rhyves), perto da chegada do portal (o servidor cria ao ligar). Ao usar o
santuário, o OTClient FolgaOt abre a janela (mod `cliente/mods/folgaot_imbuement`, opcode 204): escolha o item equipado,
o imbuement e o nível (Básico, Intrincado, Poderoso), vendo o custo e quantos materiais você tem. Em outro cliente:
`!imbuir <slot> <tipo> <nível>` e `!imbuir remover <slot> <tipo>`.
- Cada item aceita até 2 imbuements (tipos diferentes); cada um dura 20 horas. Ao olhar o item, aparece o que ele tem.
- Custo como no Tibia: 25 / +15 / +10 materiais de monstro e 7.500 / 60.000 / 250.000 gold (mochila + banco).
- Tipos: vampirismo e vazio (roubo de vida/mana), golpe (crítico com "CRÍTICO!" em cima do monstro), dano elemental
  (fogo, terra, gelo, energia, morte), proteções (fogo, terra, gelo, energia, morte, sagrado), skills (espada, machado,
  clava, distância, escudo, magic level) e velocidade (botas).
- O santuário (item 45060) não é "usar com": o `tools/ajustar_dat.py` tira essa marcação do items.otb e do Tibia.dat do
  cliente (o `montar-cliente.sh` faz isso). Script: `data/scripts/helblazer/imbuements.lua`.

## Mercado (marketplace) no depot

Ao lado de um armário de depot, o jogador abre o **Mercado**: no OTClient FolgaOt pelo botão **Mercado** do painel (ou
`!mercado`), com as abas **Comprar** (busca entre os itens à venda de todos os jogadores), **Vender** (escolhe um item da
mochila, quantidade e preço em gold ou coins) e **Minhas ofertas** (retirar). As ofertas são as mesmas da loja de jogador
(`player_shop_items`): o que vai à venda no Mercado aparece na "Loja de Fulano" e vice-versa, com a mesma taxa (10%) e o
mesmo limite (20 ofertas). Gold sai da mochila e do banco; o vendedor recebe no banco (ou coins na conta), mesmo offline.
Em outro cliente: `!mercado buscar <item>` e `!mercado comprar <número> [quantidade]` (vender: `!loja vender <preço>`).
Servidor: `data/scripts/helblazer/mercado.lua` (opcode 203); janela: `cliente/mods/folgaot_mercado`.

## Verificação do mapa

`python3 tools/auditar_mapa.py [Tibia.dat]` lê o mapa inteiro e grava `docs/auditoria_mapa.md`: teleportes com destino sem
piso, escadas e buracos sem saída (com a mesma conta do servidor), spawns de monstros e NPCs em lugar bloqueado ou em
protection zone, templos sem piso, unique ids repetidos e itens desconhecidos ou sem desenho. `python3 tools/corrigir_mapa.py`
conserta o que dá automaticamente: move os monstros/NPCs bloqueados para o piso livre mais perto (ou tira o monstro) e os
templos sem piso. Depois: `xz -T0 -6 -k -f data/world/forgotten.otbm`.

## Mercador de Loot (em cada cidade)

Ao ligar, o servidor põe um **Mercador de Loot** perto do templo de cada cidade (num piso livre a 2-8 sqm; não precisa
editar o mapa). Ele compra de uma vez todo o loot que tem preço: `vender loot` (tudo o que está na LootFOC) ou
`vender mochila` (a mochila, menos a LootFOC), confirma com `sim`, e o dinheiro vai para o banco. `preco <item>` diz o valor.
Itens raros, épicos e lendários não são vendidos. Preços: o maior valor que algum NPC paga pelo item (NPCs do FolgaOt e do
Canary), só para itens que monstros dropam, em `data/lib/core/helblazer_precos_loot.lua` (gere de novo com
`python3 tools/gerar_precos_loot.py /caminho/do/canary`). NPC: `data/npc/scripts/mercador_loot.lua`; posições:
`data/scripts/helblazer/mercador_loot.lua`.

## Centro de Treino VIP (treino online)

Portal em **Thais (32353, 32219, 7)**, na frente do Alfaiate Adalberto, **só para VIP** (a equipe passa). Leva a um prédio de
**4 andares com 480 cabines** (120 por andar): em cada cabine um **Saco de Pancada** (não bate, não anda, não morre, não dá
experiência nem loot) e o lugar do jogador na frente. Andares ligados por buraco (desce) e escada (sobe); portal de volta
para Thais em cada andar. Todo o prédio é zona sem PvP, e quem está lá dentro **não é desconectado por ficar parado**.
Se o VIP acabar, o jogador volta para Thais.

Lá dentro:
- **skills e magic level sobem 50% mais rápido** (`TREINO_ONLINE.bonus`);
- **escudo treina junto**: quem ataca o saco colado nele, de escudo na mão, ganha treino de shielding como se bloqueasse um
  golpe a cada 2 segundos (o saco não bate de verdade, então ninguém fica preso "em batalha" e dá para deslogar na cabine);
- **mana mais rápida** para o mago treinar magic level soltando magia: +1% da mana máxima a cada 2 segundos (mínimo 10);
- **relatório**: ao sair aparece quanto tempo treinou e quanto cada skill subiu; `!treino` mostra isso lá dentro.

Visual: piso diferente em cada andar (mármore branco, madeira, mármore preto e ladrilho), tapete vermelho nos corredores,
lâmpadas acesas em cima de cada cabine, bandeiras e tapeçarias, estátua de anjo e placa com o número do andar na chegada.
Para mudar andares/cabines/decoração: `tools/criar_treino.py` (gera o prédio no mapa); portal, bônus e regras em
`data/scripts/helblazer/treino_online.lua`.

## Sem bot no cliente

O cliente do FolgaOt não tem mais o bot (painel Bot / vBot): o `montar-cliente.sh` apaga o `mods/game_bot` que vem no
OTClient. Cura, combate, suporte, equipamento e cavebot (com auto explore) ficam no **Assistente** (botão Assistente ou Ctrl+J).

## Treino offline

Uma estátua no centro do **andar de cima do templo de Thais** (32369, 32241, 6), perto do portal da cidade VIP. Ao usar a
estátua, o OTClient FolgaOt abre a janela **Treino offline** para escolher a skill: espada, machado, clava, distância, escudo
ou magia (mod `cliente/mods/folgaot_treino`, opcode 202). Em outro cliente, o jogador diz `!treinar espada` (ou machado,
clava, distancia, escudo, magia) ao lado dela. Ele sai do jogo e, quando volta, ganha a skill pelo tempo que ficou fora
(mínimo 10 minutos, máximo 12 horas). Espada, machado, clava e distância também treinam o escudo. As rates do servidor
valem. A estátua é criada pelo servidor ao ligar; posição, tempos e "só VIP" ficam em
`data/scripts/helblazer/treino_offline.lua`.

## Comandos de GM rápidos

| Comando | O que faz |
|---|---|
| `./virar-gm.sh "Nome"` (na VPS) | põe o personagem na equipe: ele vira GM God toda vez que loga (pode estar logado; vale ao relogar). Sem isso os comandos abaixo não funcionam |
| `/equipe`, `/equipe add Nome`, `/equipe tirar Nome` | (God, no jogo) lista, põe ou tira alguém da equipe |
| `/speed 2000` | velocidade alta (continua ao relogar); `/speed normal` volta ao normal; máximo 3000 |
| `/vip Nome, 365` | dá dias de VIP para a conta do jogador (online) |
| `/kit` ou `/kit Nome` | set completo da vocação (equipado), mochila com poções/runas e 10kk no banco |
| `/coins Nome, 1000` | dá FolgaCoins (FOC) |
| `/i crystal coin, 100` | cria um item (aqui: 100 crystal coins) |

## Instalador do cliente e atualização automática

- O `publicar-cliente.sh` gera o **FolgaOt-Instalador.exe** (NSIS, `cliente/instalador/folgaot.nsi`) e publica em
  `/downloads/FolgaOt-Instalador.exe` (a página "Baixar cliente" mostra ele primeiro; o .zip continua como opção).
- O instalador não pede administrador: instala em `%LOCALAPPDATA%\FolgaOt`, cria atalho na área de trabalho e no menu
  Iniciar, registra o desinstalador (Configurações > Aplicativos) e abre o jogo no fim. Rodar de novo atualiza por cima.
- Atualização automática: ao abrir, o cliente pergunta ao site (`atualizar_cliente.php`) o que mudou, baixa só esses
  arquivos (e o .exe novo, se mudou) e reinicia sozinho. Basta rodar `./publicar-cliente.sh` na VPS depois de qualquer mudança.

## Gráficos do Tibia atual (cliente)

O cliente usa os gráficos do Tibia 15.25 (assets em `data/things/1525`) com o protocolo 8.60 do servidor. Os ids de item, roupa e
efeito do servidor já são os do Tibia atual, então o mapa e os itens aparecem certos (só 48 itens do mapa, de enfeite, não existem no 15).

- O OTClient Redemption 4.2 precisa de um patch (`cliente/otclient/folgaot-graficos15.patch`): o recurso `GameProtobufAssets` faz o
  cliente 8.60 ler os gráficos novos. O `.exe` é compilado pelo GitHub Actions (`.github/workflows/cliente-otclient.yml`, roda sozinho
  quando o patch muda, ou pelo botão "Run workflow") e fica no Release `cliente-otclient` do repositório.
- O `montar-cliente.sh` (e o `publicar-cliente.sh`) baixa esse `.exe`, aplica a parte Lua do patch nos módulos e baixa os gráficos do
  repositório `dudantas/tibia-client` (branch version-15.25, ~100 MB).
- Efeitos e projéteis do Tibia atual (184 efeitos, até o id 303, e 57 projéteis): o cliente com os gráficos 15 se identifica como
  sistema 21 (`CLIENTOS_FOLGAOT15`) e recebe o efeito com 2 bytes; quem ainda usa o cliente 8.60 recebe um efeito parecido
  (`efeitoParecido` em `src/protocolgame.cpp`). Os nomes novos (`CONST_ME_PINK_ENERGY_SPARK`, `CONST_ANI_DIAMONDARROW`...) valem no Lua
  e nos arquivos de monstro.
- Avatares (Steel, Light, Nature, Storm) com a roupa de avatar do Tibia atual e familiares com a aparência oficial
  (Grovebeast, Skullfrost, Emberwing, Thundergiant).
- Roupas e montarias do Tibia 15: +98 roupas (outfits.xml, entre `TIBIA 15 INICIO/FIM`) e +33 montarias (ids 204-236).
  As montarias entram sozinhas na Store; das roupas, as de Store do Canary entram na Store (preço do Canary / 3) e as de
  quest que nenhuma quest daqui dá também (350 FOC). Na Store, Outfits e Montarias são divididos por letra: cada categoria
  vai numa mensagem para o cliente e ela tem no máximo 8 KB (`Player.sendExtendedOpcode` avisa no console se passar).
- `tools/ajustar_appearances.py`: `sincronizar` deixa empilhável/fluido/poça iguais ao `items.otb` (no Tibia 15 ~200 itens, como ossos e lixo, viraram empilháveis; sem isso o mapa se desencontra) e `semmultiuse` tira o "usar com".

- Atalhos como no Tibia atual: a barra de ações usa F1–F12 e Shift+F1–F12 (barra 1) e Ctrl+F1–F12 (barra 2), com chat ligado ou
  desligado (o `montar-cliente.sh` ajusta o `cipsoft-default-options-minimal.json`). O gerenciador antigo (Ctrl+K) não cria mais teclas
  vazias que roubavam essas teclas da barra (`cliente/mods/folgaot/folgaot.lua`). Quem já tinha a barra configurada pode voltar ao
  padrão em Opções > Hotkeys.

## Conteúdo do Tibia atual que faltava (dezembro)

- Marinheiro Folga leva também a **Candia, Marapur, Silvertides e Moonfall** (chegada no templo de cada uma).
- **Rotten Blood** (Ichgahal, Murcion, Chagorz, Vemiath e Bakragore), **Timira the Many-Headed** (Marapur) e **The Primal
  Ordeal** (Magma Bubble, The Primal Menace) portados do Canary com os monstros. A camada de compatibilidade ganhou
  `Zone:getItems()` e `ZoneEvent` (entrar/sair de zona).
- Varredura visual do mapa: `tools/auditar_visual.py <assets do Tibia 15>` (itens sem desenho, água com coisa por cima, pisos
  sem chão; resumo em `docs/auditoria_visual.md`). Corrigidos 48 pisos com água antiga sem desenho (porto de Thais, poças de
  Darashia) e 81 emendas de costa entre o mapa antigo e o importado (agora iguais ao Tibia).
  `tools/otbm_escrita.py` ganhou `editar_itens` (troca/tira itens de um piso sem mexer no resto).

## Bênçãos como no Tibia

Cada bênção é comprada no NPC dela: Eremo (Wisdom of Solitude), Kawill ou Pydar (Spark of the Phoenix), Edala (Fire of the
Suns), Norf (Spiritual Shielding) e Humphrey (Embrace of Tibia). As cinco de uma vez só com o **Henricus** (Thais, diga
`blessing`), para quem terminou a quest The Inquisition; ele cobra só as que faltam. Preço do Tibia: 2.000 gold até o level
30, +200 por level, 20.000 do 120 em diante; VIP tem 20% de desconto; paga da mochila e do banco. `!bless` mostra as suas
bênçãos e onde comprar (não vende mais as cinco); `!bless twist` compra a Twist of Fate. A venda dos NPCs
(`StdModule.bless` em `data/npc/lib/npcsystem/modules.lua`) aceita os NPCs antigos e os do Canary (numeração convertida).

## Tetos flutuantes ("sombras" do nada) no mapa

O `tools/importar_mapa_todo.py` trouxe do Canary cada piso que o nosso mapa não tinha. Onde o Tibia atual construiu uma casa
ou telhado em cima de um terreno que no nosso mapa antigo continua grama/areia/pântano, veio só o andar de cima e ele ficava
flutuando (o jogador via uma sombra, como em 32449, 32236, 7). `tools/remover_tetos_flutuantes.py <mapa antes da importação>
<otservbr.otbm> --aplicar` acha e tira esses pisos (10.167 pisos em 646 lugares: Thais, Venore, Ankrahmun...); o lugar volta a
ficar como no mapa antigo. Rode de novo depois de importar mapas.

## Atualização automática do cliente: diagnóstico

`./diagnosticar-atualizacao.sh` (na VPS) confere cada passo: endereço gravado no cliente publicado, lista de arquivos,
resposta do `atualizar_cliente.php` pelo mesmo endereço que o cliente usa, download de um arquivo, `.json` liberado no nginx e
se o publicado é o código atual. O cliente espera o site por até 50 s enquanto o logo gira (58 s na abertura) e anota o motivo
de uma falha em `otclient.log` (linha `[FolgaOt] atualizacao automatica`). Cliente instalado antes da atualização automática
existir precisa ser instalado de novo uma vez.

## Arcos de vida e mana em volta do personagem

O OTClient desenha arcos de vida (verde) e mana (azul) em volta do personagem (módulo `game_healthcircle`), que pareciam uma
"sombra" aparecendo do nada. O `mods/folgaot` desliga os dois na primeira vez que o cliente abre; quem quiser liga de novo nas
opções do cliente (Health Circle).

## Corpos dos monstros (tempo para sumir)

Os corpos seguem as etapas do Tibia atual, mais rápidas: corpo fresco 5 s, depois 1 min 30 s, 1 min 30 s e 30 s (cerca de
3,5 min no total; no Tibia são 11 min). Antes, as etapas vindas das conversões estavam embaralhadas e alguns corpos levavam até
70 min (rotworm 55 min, dragon 40 min). Os monstros do Canary que caíam com o corpo de outro bicho (corpo padrão da raça, porque o
cliente 8.60 não desenhava o original) voltaram ao corpo original (83 monstros; 247 corpos novos no items.otb).

- `tools/corpos_tibia.py <items.xml do Canary> aplicar --porcento 30`: refaz `duration` e `decayTo` das etapas de todos os corpos
  usados por monstros, com os tempos do Canary × porcento (ponte pelo client id do `items.otb`). Rode de novo se importar monstros
  novos. Sem `--porcento` fica igual ao Tibia.
- Corpos sem decomposição no `items.xml` (Dark Knight, bosses de Ferumbras, Lava Lurker... o mesmo item serve de enfeite no mapa)
  somem 3 min depois da morte do monstro (`src/creature.cpp`).

## Raids do Tibia

61 raids do Tibia (Canary) em `data/raids/` (bloco "RAIDS CANARY" do `raids.xml`): Orshabaal, Ferumbras, Morgaroth, Ghazbaran,
Undead Cavebear, Zushuka, as hordas de orcs, minotauros, piratas, dragões... Cada uma acontece sozinha, com aviso para o servidor todo,
em média 3x mais espaçado que no Canary (uma raid a cada ~25 min no servidor). GM: `Game.startRaid("Orshabaal")`.
`tools/importar_raids.py <pasta do canary>` refaz a lista (só entra raid com todos os monstros e o lugar no nosso mapa).

## Proficiência de arma

Como a Weapon Proficiency do Tibia atual, simplificada (`data/scripts/helblazer/proficiencia.lua`, tabela
`folgaot_proficiencia`): cada arma (tipo do item) ganha a experiência dos monstros mortos com ela na mão. São 7 níveis
(10k, 50k, 200k, 600k, 1,5M, 4M e 10M de experiência); em cada um o jogador escolhe 1 de 2 vantagens: +dano, chance de
crítico (+50% de dano), roubo de vida/mana, dano em bosses ou dano do crítico. Valem com a arma na mão, contra monstros.
`!proficiencia` (arma na mão), `!proficiencia escolher <nível> <1/2>`, `!proficiencia trocar` (100k gold por nível),
`!proficiencia lista`. A tabela `PROFICIENCIA` no começo do arquivo muda os níveis e as vantagens.
No OTClient FolgaOt: janela **Proficiência** (botão, Ctrl+Shift+P ou `!proficiencia`; mod `cliente/mods/folgaot_proficiencia`,
opcode 216) com a arma na mão, barra de progresso e as vantagens de cada nível em botões.

## Cyclopedia do personagem e conquistas

Janela **Cyclopedia** no cliente (botão Cyclopedia, Ctrl+Shift+C ou `!cyclopedia`; mod `cliente/mods/folgaot_cyclopedia`,
servidor `data/scripts/helblazer/cyclopedia.lua`, opcode 215). Abas: Personagem (experiência, vida, mana, stamina, banco, VIP,
tempo de jogo, skills), Conquistas (as 418 do Tibia e do FolgaOt, com filtro Obtidas/Faltam/Do FolgaOt e busca; as secretas só
mostram a descrição depois de ganhas), Mortes (as 15 últimas) e Recordes (bosses, bestiário, Mercado, arena).
Conquistas novas do FolgaOt (514–520): 7 e 30 dias de recompensa diária, tutorial, primeira venda e 100 vendas no Mercado,
chefe de horda sazonal e 50 bosses diferentes. O cliente recebe o mod pela atualização automática (`./publicar-cliente.sh`).

## Mercado no site

Página **Mercado** (Comunidade): todas as ofertas do Mercado do jogo (tabela `player_shop_items`), com imagem, nome, quantidade,
preço (gold ou coins) e vendedor, busca, filtro de moeda e ordem por preço, mais as últimas vendas. Só consulta: comprar e vender
continua no depot (`!mercado`). Nomes e imagens de todos os itens que podem ser pegos: `python3 tools/gerar_mercado.py <assets do
Tibia 15>` (grava `site/mercado/`; as imagens que já existem na página Itens são reaproveitadas). `./instalar-site.sh` publica.

## Tutorial do cliente (Tibia 15)

`!tutorial` (`data/scripts/helblazer/tutorial15.lua`): 7 páginas com a barra de ações (F1–F12, Shift, Ctrl), magias e recarga,
andar e viajar, loot, hunts e sistemas, e o que fazer todo dia. `!tutorial proximo`/`anterior`/`<n>`. No fim, prêmio de
20k gold e 50 poções (uma vez). Quem ainda não terminou recebe o aviso no login.

## Recompensa diária (Daily Reward)

`!diario` (ou o santuário da casa) uma vez por dia; dias seguidos aumentam o prêmio (7 dias, tabela `HELBLAZER_DIARIO` em
`data/lib/core/helblazer_sistemas.lua`): gold, poções, FolgaCoins, prey wildcards (dias 3, 5 e 7) e 30 min de XP Boost (dia 6).
Bônus da área de descanso (protection zone ou casa) pela sequência, como no Tibia: 2 dias vida, 3 mana, 4 stamina, 5 soul
(`HELBLAZER_DIARIO_DESCANSO`). `!diario info` mostra a sequência, os bônus ativos e o prêmio de cada dia.
No OTClient FolgaOt: janela **Recompensa diária** (mod `cliente/mods/folgaot_diario`, opcode 217) com os 7 dias, os bônus de
descanso, o botão Pegar e o tempo para a próxima; abre sozinha no login quando tem recompensa para pegar.

## Boosted Boss e ranking semanal de bosses

`data/scripts/helblazer/boss_boosted.lua`: todo dia um boss do Bosstiary (sorteado entre os que já foram mortos no servidor) é o
**Boosted Boss**: conta 2 mortes no Bosstiary, o dono do corpo sempre ganha o loot duas vezes e vale 3 pontos no ranking da semana
(o Boss do dia das salas também vale 3; os outros bosses, 1). Segunda 00:00 os 3 primeiros ganham 30/20/10 FolgaCoins
(`BOSS_SEMANA.premios`), com aviso no jogo e no Discord. `!boosted` mostra o Boosted Boss; `!bosses semana` o ranking.
Site: Rankings do FolgaOt > Bosses da semana.

## Eventos sazonais

Ligam e desligam sozinhos pela data (`data/scripts/helblazer/eventos_sazonais.lua`):
Halloween (20/10–05/11), Natal (10/12–06/01), Páscoa (1 semana antes e depois do domingo de Páscoa) e Orcsoberfest (25/09–10/10).
Durante o evento todo monstro pode deixar os itens do evento no corpo (doces, bengala de doce, presentes, ovos, cerveja...)
e a cada 45 min uma horda com o chefe do evento aparece em volta do templo de uma cidade (some em 30 min).
`!sazonal` mostra o evento atual e o próximo. GM: `/sazonal horda`.

## Recarga das magias e velocidade (config.lua)

- `recargaMagiasPorcento = 50`: a recarga de cada magia e dos grupos secundários (focus, crippling...) fica com 50% da do Tibia
  atual; o grupo de ataque (2 s) e o de cura (1 s) não mudam. O cliente recebe o valor (opcode 214) e mostra o tempo certo na barra.
- `velocidadePorcento = 130`: velocidade dos personagens +30% (no Tibia: 220 + 2 por level). O teto passou de 1500 para 2000.
- Sem essas linhas no config.lua o servidor usa 50 e 130. Mudou o valor? Basta reiniciar o servidor (`systemctl restart helblazer`).

## Magias (como no Tibia atual)

Cada magia tem a sua recarga e a do grupo dela (ataque, cura, suporte e os grupos secundários focus, crippling, special,
ultimate strikes e great beams), como no Tibia atual: depois de um *exori gran con* você pode usar outra magia de ataque 2 s depois,
mas o *exori gran con* só volta em 8 s. Antes, no 8.60, a recarga de uma magia bloqueava todas as outras do mesmo tipo.

- Servidor: condições `CONDITION_SPELLCOOLDOWN` (subId = id da magia) e `CONDITION_SPELLGROUPCOOLDOWN` (subId = grupo).
- `data/spells/spells.xml`: atributos `spellid`, `group`, `secondarygroup`, `groupcooldown` e `secondarygroupcooldown`.
- `data/scripts/spells/tibia_atual.lua`: tabela `OFICIAL` com os valores do Canary (id, grupos, recargas, level e mana); avatares com 15 min.
- Só magias que existem no Tibia 2025: as da planilha que não existem (Forked Thorns, Forked Glacier, Death Echo, Shield Bash,
  Shield Slam, Ethereal Barrage, Divine Barrage, Shared Conservation, Elemental Synthesis, Divine Defiance, Master of Decay/
  Flames/Thunder) ficam de fora (`FORA_DO_TIBIA` em `tibia_atual.lua`).
- Expose Weakness (*exori moe*) e Sap Strength (*exori kor*) do sorcerer: +5% de dano recebido / -10% de dano causado nos monstros, 16 s.

## Hospedagem (VPS)

Recomendado: VPS com Ubuntu 22.04/24.04, **8 GB de RAM**, 2–4 vCPU, 50 GB NVMe, datacenter em São Paulo.
Na VPS, logado como root (`ssh root@IP_DA_VPS`), um comando instala tudo (servidor, banco, site, firewall, fail2ban,
backup diário do banco em `/opt/backups`):

```bash
curl -fsSL https://raw.githubusercontent.com/fellipelima-ti/otserver-860/claude/jolly-cerf-yen2gz/preparar-vps.sh | bash
```

Rodar de novo atualiza o servidor (o banco não é apagado).

**Página Monstros e loot** (menu Biblioteca): todos os monstros do servidor com imagem, vida, experiência e loot (item,
quantidade e chance), com busca por monstro ou item. Os dados e as imagens ficam em `site/bestiario/`; depois de mudar
monstros ou loot, gere de novo com `python3 tools/gerar_bestiario.py <pasta data/things/1525>` (gráficos do Tibia 15, pelo
`tools/sprites15.py`; o modo antigo `<Tibia.dat> <Tibia.spr>` continua) e rode o `./instalar-site.sh`. A página Itens também:
`python3 tools/gerar_itens.py <pasta data/things/1525>`. E a página Magias: `python3 tools/gerar_magias.py <pasta data/things/1525>
<spell-icons-32x32.png> <modules/gamelib/spells.lua>` (os dois últimos vêm do OTClient).

**Desenho da LootFOC:** a LootFOC tem desenho próprio (saco medieval vermelho e preto com o F dourado do FolgaOt): item 57360 no
servidor e 53074 no cliente. O desenho fica em `cliente/folgaot_sprites/mochila_lootfoc.png` (32x32) e o `montar-cliente.sh` cria
uma folha de sprites nova nos gráficos do Tibia 15 com ele (`tools/ajustar_appearances.py ... desenho 53074 <png>`). As LootFOCs
antigas (jewelled backpack) viram a mochila nova quando o jogador loga, com tudo dentro. Imagem grande para o site:
`site/templates/folgaot/images/lootfoc.png`.

**Página Itens** (menu Biblioteca): todos os equipamentos do jogo separados por categoria (capacetes, armaduras, calças,
botas, escudos, espadas, machados, clavas, distância, munição, varinhas, amuletos, anéis e mochilas), com imagem, ataque,
defesa, armadura, bônus, proteções, level e vocação para usar, peso, quanto o Mercador de Loot paga e quem dropa (com link
para a página Monstros e loot). Filtros por categoria e vocação, busca e ordem por nome, level, força ou preço. Dados em
`site/itens/`; gere de novo com `python3 tools/gerar_itens.py <Tibia.dat> <Tibia.spr>` (rode antes o gerar_bestiario.py,
de onde vem o "quem dropa") e o `./instalar-site.sh`.

**Página Magias** (menu Biblioteca): todas as magias e runas com o ícone do jogo, palavras, level, mana, vocações e uma
prévia animada (o personagem lança a magia, o projétil voa e o efeito aparece na área real dela). Filtros por vocação e
tipo, busca e "só as exclusivas". Os dados e as imagens ficam em `site/magias/`; depois de mudar magias, gere de novo com
`python3 tools/gerar_magias.py <Tibia.dat> <Tibia.spr> <spell-icons-32x32.png> <modules/gamelib/spells.lua>` (os dois
últimos são do OTClient) e rode o `./instalar-site.sh`.

**Confirmação de e-mail e chave de recuperação:** ao criar a conta, o jogador recebe um e-mail para confirmar o endereço.
Ao clicar no link, a conta ganha uma **chave de recuperação de 32 caracteres** (letras e números), que aparece na tela e
chega por e-mail; ela vale na página "Perdi minha conta" mesmo sem o e-mail. Quem ainda não confirmou vê um aviso ao entrar
no jogo. Para ligar o envio de e-mail na VPS: `./configurar-email.sh` (pergunta o servidor SMTP, o e-mail e a senha de app,
digitada escondida). Gmail precisa de "senha de app" (Conta Google > Segurança > Verificação em duas etapas > Senhas de app).

**Domínio do site (https://folgaot.tech):** no painel do domínio crie dois registros DNS tipo **A** — `@` e `www` —
com o IP da VPS. Depois, na VPS: `cd /opt/helblazer && ./configurar-dominio.sh folgaot.tech seu@email.com`
(põe o domínio no nginx e ativa o HTTPS com Let's Encrypt, que renova sozinho). No fim ele mostra o IP; monte o cliente dos jogadores com
`sudo ./cliente/montar-cliente.sh /mnt/c/FolgaOt-online IP_DA_VPS`.

## Premium

`freePremium = true` no `config.lua`: todo mundo tem premium (magias premium, promoção etc.). Se um dia você quiser vender premium, mude para `false`.

## O que foi corrigido em relação ao original

- **Não compilava no Ubuntu 24.04** (erro com o GCC 13 em `src/lockfree.h`): corrigido.
- **Hunts vazias:** o downgrade vinha com só 12 monstros, mas o mapa tem spawns de 47 tipos. Faltavam trolls, wolves, cyclops, amazons, ghouls e muitos outros. Foram adicionados os 47 que faltavam.
- **Cyclops** tinha o arquivo mas não estava registrado em `monsters.xml`: corrigido.
- **Loots que não existem no 8.60** (medicine pouch, bag of apple slices, coal) quebravam o loot de Swamp Troll, Witch e Carrion Worm: removidos.
- O servidor agora liga **sem nenhum erro ou aviso** no console.
- Mensagens de login em português.
- **Promoção sumia sem premium:** o login rebaixava a vocação de quem não era premium. Removido.
- **Armas/magias/equipamentos só passavam uma promoção adiante:** corrigido no código (C++) para valer em toda a cadeia de promoções.
- **Magias premium inacessíveis** (não há como comprar premium): `freePremium` ativado.
- **Conta de admin não era God:** o `criar-conta.sh --admin` criava a conta com tipo 5 (community manager). Agora usa o tipo 6 (God).

## Mapa

O mapa junta o **nosso mapa original** (5 cidades) com o **continente do Tibia global 8.60**. As coordenadas não se sobrepõem, então os dois convivem no mesmo arquivo.

| Nossas cidades | Cidades globais |
|---|---|
| Trekolt (inicial), Rhyves, Varak, Jorvik, Saund | Venore, Thais, Kazordoon, Carlin, Ab'Dendriel, Rookgaard, Liberty Bay, Port Hope, Ankrahmun, Darashia, Edron, Svargrond, Yalahar, Gengia, Oken, Vilarejo e "gm" |

- As cidades globais têm os spawns originais (uns 38 mil monstros), 1026 casas e 550 NPCs: lojas, bancos e barcos entre as cidades.
- Monstros de versões depois da 8.60 (os lizards e draken de Zao, por exemplo) ficaram de fora, porque não existem nos gráficos do 8.60.
- **Memória:** com o mapa inteiro, o servidor usa uns **2,5 GB de RAM**. No Ubuntu do Windows (WSL), o padrão é a metade da RAM do PC, o que basta para um PC de 8 GB ou mais.
- O mapa fica **comprimido** no GitHub (`data/world/forgotten.otbm.xz`), porque o arquivo inteiro passa de 100 MB. O `install.sh` descomprime sozinho. Por isso, **sempre rode o `install.sh` depois de atualizar**.
- Para editar o mapa, use o **Remere's Map Editor** com os arquivos do cliente 8.60. Os spawns ficam em `forgotten-spawn.xml` e as casas em `forgotten-house.xml`. Depois de editar, comprima de novo com `xz -9 -k data/world/forgotten.otbm`.
- Como o mapa foi montado: `tools/juntar_mapas.py` (junta os .otbm, renumera casas e cidades, **traduz os itens** do mapa global pela tabela `tools/traducao_global860.json` e tira os itens de `tools/remover_itens.txt`) e `tools/juntar_spawns_casas.py` (junta spawns e casas).
- **Por que traduzir:** o mapa global foi feito para o TFS 0.4, que numera alguns itens diferente do nosso. Sem a tradução, 284 mil itens apareciam trocados (pisos bloqueados, objetos errados). A tabela usa o desenho do item (client id) como ponte: `tools/tabela_traducao.py`.

## Créditos e licença

- The Forgotten Server, por Mark Samman e a comunidade OTLand
- Downgrade 8.60 por Nekiro
- Monstros adicionados do TFS 1.4.2 oficial
- 305 monstros da era 8.60: [otg-br/global860](https://github.com/otg-br/global860) (GPL-2)
- Mapa global 8.60, NPCs e spawns: [otservme/global860](https://github.com/otservme/global860) (Global 8.60 do Chaito, TFS 0.4)

Licença GPL-2.0 (veja `LICENSE`). O `key.pem` é a chave RSA padrão do OT, a mesma que o OTClient usa.

## Soul Pit e Animus Mastery (Tibia 2025)

- **Soul cores** caem dos monstros (0,5% por monstro morto com dono; 15% de ser do proprio monstro, senao de outro da mesma classe do bestiario). **Soul prism** cai em 0,1%.
- **Fundir:** usar um soul core em outro troca os dois por um soul core aleatorio.
- **Arena:** `!tp soulpit` (32373, 31158, 8). O grupo (ate 5) fica nos pisos ao lado do obelisco (32375, 31157, 8) e um deles usa o soul core no obelisco.
- **Ondas:** 4 ondas do monstro do core com pilhas x1, x5, x15 e o chefe x40. As pilhas tem vida x pilha e batem mais forte; o chefe ganha critico forte ou fica mais resistente com menos vida. O limite e de 10 minutos.
- **Recompensa:** vencer da a **Animus Mastery** do monstro: +1% de experiencia contra ele (+0,1% a cada 10 masteries, ate 4%) e a conquista "Mestre das Almas". Veja com `!animus`.
- Os ajustes ficam em `SOULPIT` em `data/scripts/helblazer/soulpit.lua`; os dados, na tabela `folgaot_animus`.
- Os itens (673 soul cores, soul prism e obelisco) foram adicionados ao items.otb/items.xml por `tools/estender_itens15.py`. Por isso a VPS precisa de `./install.sh`.

## Spike Tasks (Tibia atual)

- **Entrada:** `!tp spike` (32243, 32598, 8) ou o portal da Gnomebase (32624, 31853, 11). Os portais entre os andares do Spike pedem level 80 para descer.
- **Tarefas diarias** (cada uma volta 20 h depois de entregue) com tres gnomos:
  - **Gnomilly** (andar 9, level 25+): pacificar, cavar montes com a spirit shovel, rastrear com o ghost detector, matar.
  - **Gnombold** (andar 11, level 50+): cargas geomanticas, fertilizar cogumelos, destruir ninhos, matar.
  - **Gnomargery** (andar 14, level 80+): entregar suprimentos, relatorios dos gnomos disfarcados, medir a temperatura da lava, matar 7 drillworms.
- **Recompensa:** cada tarefa entregue da experiencia e 1 ponto de fama do Spike (storage 62309). Com 100 pontos, a **Gnommander** vende a roupa Cave Explorer e os addons (100 de fama mais gold cada).
- **Codigo:** os scripts vem do Canary (`data/scripts/quests_canary/spike_tasks` e `the_spike_tasks`). Os NPCs usam `data/npc/scripts/canary/gnom*.lua`; fama e `string.diff` ficam em `data/npc/lib/canary_compat.lua`.

## Killing in the Name of (Paw and Fur)

- **Grizzly Adams** (Port Hope 32694, 32767, 6 e o outro em 32353, 32209, 7): `hi`, `join` para entrar na Paw and Fur e `task` para pegar uma tarefa de caca da sua faixa de level. Pode ter ate 3 tarefas ao mesmo tempo.
- **Entrega:** mortes em grupo contam para todos. Com as mortes feitas, `task` ou `report` entrega a tarefa: da experiencia, pontos da sociedade e, nas tarefas com boss, libera o portal do boss.
- **Ranks:** os pontos sobem o rank (Huntsman, Ranger, Big Game Hunter, Trophy Hunter, Elite Hunter); pedir `promotion` ao Grizzly. O rank libera a loja dele (`trade`).
- **Bosses:** os 28 portais (The Snapper, Hide, Deathbine, The Many, Leviathan...) levam a uma sala com o boss; ha 10 minutos para matar e pegar o loot.
- **Codigo:** do Canary, em `data/scripts/quests_canary/killing_in_the_name_of`, na lib `data/scripts/lib/quests_canary_killing_in_the_name_of.lua` e no NPC `data/npc/scripts/canary/grizzly_adams.lua`.
- **Storages:** ficam em 102165-103000 (o layout do Canary + 60000) para os contadores com varios monstros (macacos, quaras, drakens) baterem entre o NPC e o script.

## Deeplings (Navigator e os bosses Jaul, Tanjis e Obujos)

- **Inicio:** fale com o **Navigator** (33640, 31379, 9) a partir do level 100: `hi`, `mission` e `yes`. Ele indica cada etapa com a posicao.
- **Etapas:**
  1. Bater nos cristais vermelhos das cavernas a oeste (andar 14) ate sair a rough gem. Um guarda aparece.
  2. Usar a rough gem no vortice (33415, 31259, 15) para ter a blood red gem.
  3. Voltar ao Navigator, por a joia na estatua de Qjell (33445, 31271, 14) e abrir o bau antigo (33604, 31369, 15).
  4. Pedir outra `mission`, revirar os corais das cavernas a leste ate achar o objeto e usa-lo na rampa (33509, 31189, 14).
- **Bosses:** Jaul, Tanjis e Obujos nascem a cada 30 min. Quem matou o boss e terminou a missao abre o bau dele uma vez por morte; o bau da trofeu, gold e chance de item raro.
- **Codigo:** do Canary, em `data/scripts/quests_canary/deeplings_worldchange`. O Canary nao tinha quem iniciasse nem avancasse as etapas, e a estatua travava a quest; o Navigator (`data/npc/scripts/canary/navigator.lua`) agora conduz a missao. Os portais dos bosses do Canary nao existem no mapa e ficaram de fora.
- **Storage:** 52722.

## Cyclopedia oficial do Tibia 2025 no cliente

- **O que e:** o cliente 15 traz a Cyclopedia do OTClient, que se descarregava em servidores abaixo do 13.10. A copia em `cliente/modules/game_cyclopedia/game_cyclopedia.lua` nao se descarrega mais (procure FolgaOt no arquivo).
- **Ponte:** como o protocolo 8.60 nao tem as mensagens da Cyclopedia, os mods trocam as chamadas dela por acoes `cy_*` dos nossos opcodes, e o servidor responde no formato que a Cyclopedia espera:
  - **Bestiary e Charms** (opcode 205, `folgaot_bestiario` e `bestiario.lua`): classes e racas do Tibia (`FOLGAOT_RACAS`), progresso, status, resistencias, loot por raridade e charms (desbloquear, colocar, tirar).
  - **Bosstiary** (opcode 205, `bosstiario.lua`): os mesmos limites do Tibia (Bane 25/100/300, Archfoe 5/20/60, Nemesis 1/3/5).
  - **Character** (opcode 215, `folgaot_cyclopedia` e `cyclopedia.lua`): General Stats, Combat Stats (ataque e elemento da arma, defesa, armadura, protecoes por elemento, bencaos, critico e leech), Store Summary (XP Boost, bencaos, prey, coringas, hirelings e as ultimas compras), estado da conta (VIP aparece como Premium), Recent Deaths, Recent PvP Kills, Item Summary (equipados, mochila e depots) e Appearances (roupas e montarias liberadas).
  - **Houses** (opcode 215): as casas do jogador ou de uma cidade, com tamanho, camas, aluguel, dono e o leilao do site. Os botoes de lance, mudanca e transferencia mandam para o site. A aba le uma tabela `HOUSE` que o cliente nao traz; ela e montada com as nossas casas.
  - **Rodape:** o ouro (mao + banco) e os pontos de charm, ja que o 8.60 nao manda saldo.
- **Sem dados (ficam vazias):** Boss Slots e as subabas de combate do 14.10, porque o FolgaOt nao tem esses sistemas.
- **Botoes:** o do bestiario abre a Cyclopedia. A nossa janela antiga de conquistas e recordes continua no botao "Conquistas e recordes (FolgaOt)" (Ctrl+Shift+C).

## Janela de Prey oficial do Tibia 2025

- **Janela:** o cliente usa a janela de Prey do OTClient (botao "Prey Dialog" e o rastreador de prey na lateral), ligada ao nosso Prey (`data/scripts/helblazer/prey.lua`, opcode 206).
- **Copia ajustada:** `cliente/modules/game_prey/prey.lua` abre a janela quando o mod `folgaot_prey` esta carregado. Ligar a feature GamePrey nao serve: ela muda a leitura de um pacote e o protocolo 8.60 se perde.
- **Ponte** (`cliente/mods/folgaot_prey`):
  - escolher um dos 9 monstros;
  - lista nova (gratis a cada 20 h ou gold);
  - trocar o bonus (1 coringa);
  - escolher qualquer monstro da lista completa (5 coringas);
  - troca automatica de bonus e prey travado.
- **Rodape:** os coringas e o ouro (mao + banco) aparecem nele.
- **Tarefas de caca:** o botao antigo agora se chama "Tarefas de caca" e abre uma janela so com as Tarefas de caca e a Loja de tarefas (a aba de Prey antiga sumiu; a Prey fica so na janela oficial).

## Thais decorada para a inauguracao

- **O que e:** `data/scripts/helblazer/decoracao_thais.lua` enfeita Thais quando o servidor liga. Nada e gravado no mapa.
- **Enfeites:**
  - varais de bandeirinhas coloridas e estandartes reais por cima das ruas e pracas a ceu aberto (cerca de 1.600);
  - serpentinas, fitas e fogos no chao, inclusive no templo e nas lojas (cerca de 370);
  - baloes, lampioes e festoes nas paredes viradas para a rua (cerca de 220).
- **Regras:** so em pisos livres, nunca em casas nem em escadas, e nada bloqueia passagem. Os enfeites tem o action id 46990, e os jogadores nao conseguem move-los nem pega-los.
- **Desligar:** `DECORACAO.ativa = false` no arquivo (vale ao reiniciar), ou `/decoracao off` e `/decoracao on` no jogo (GM). A densidade de cada tipo tambem fica na tabela `DECORACAO`.

## Balanceamento das hunts do !tp (dezembro de 2026)

- **Iksupan:** passou de level 60 para level 100 (500 gold). A area e enorme e dava cerca de 9 vezes a experiencia da hunt de Dragons.
- **Demons:** o `!tp demons` levava a uma sala minuscula com 6 demons. Agora leva a uma hunt de demons do mapa do Tibia, em 33471, 32070, 10. Sao 4.300 pisos com 35 demons, 41 grim reapers e 41 metal gargoyles, e a chegada fica longe dos monstros.
- **Vampires:** 8 vampiros a mais espalhados pela caverna (15 no total). Ficam no bloco "FOLGAOT BALANCEAMENTO" do `forgotten-spawn.xml` e tambem no `tools/spawns_extras.xml`.
- **Cobranca:** o `!tp` agora cobra da mochila ou do banco.
- **Guia de hunts:** regerado com `python3 tools/gerar_guia_hunts.py`.

## Testes no jogo (dezembro de 2026): o que foi conferido e corrigido

- **Conferido no cliente:**
  - Soul Pit: fusao de soul cores, queda de soul core e soul prism dos monstros.
  - Deeplings: baus de Tanjis e Obujos.
  - Grizzly Adams: promocao de rank, loja e tarefa dos Drakens com os 4 tipos.
  - Spike: as 12 tarefas (pacificadores, monte, detector de fantasmas, cogumelos, ninhos disfarcado, cargas com a pedra-ima, entregas aos Gnome Troopers, relatorios disfarcados, lava e as tres de matar) e as entregas ao Gnombold.
- **Corrigido:**
  - os 674 itens novos (soul cores, soul prism) vinham do Canary sempre com o artigo "an"; agora "a" ou "an" pelo nome, no `items.xml` e no `tools/estender_itens15.py`;
  - a loja de NPC do Canary mostrava tudo para todos; agora respeita o storage minimo de cada item (trofeus do Grizzly Adams por rank);
  - a pedra-ima do Spike comparava com ids de cliente e chamava `Position.getFreePosition`, que nao existia;
  - o Gnombold falava em oito ninhos, mas a tarefa conta cinco.

## Market oficial do Tibia 2025 no cliente

- **Como abrir:** o botao "Mercado" e o depot abrem a janela de Market do OTClient, ligada ao nosso mercado (`data/scripts/helblazer/mercado.lua`, opcode 203, acoes `mk_*`; ponte no mod `cliente/mods/folgaot_mercado`).
- **Funcionamento:**
  - **Ofertas de venda:** sao as ofertas em gold das lojas de jogador (o mesmo estoque da loja e do site).
  - **Comprar:** aceita a oferta; o gold sai da mochila e do banco, e o vendedor recebe menos a taxa.
  - **Vender:** "Criar oferta de venda" poe a venda um item da mochila. O Market mostra como "no depot" os itens que estao na mochila.
  - **Minhas ofertas e cancelar:** mostra as ofertas do jogador; cancelar devolve o item para a mochila.
  - **Historico:** mostra as vendas do jogador.
- **Limites:** nao ha ofertas de compra (o FolgaOt usa lojas de jogador). As ofertas em coins continuam so no site e na loja do jogador.
