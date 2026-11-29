# Cliente FolgaOt (OTClient Redemption 4.2)

Esta pasta tem a mesma estrutura do OTClient. **Copie tudo o que está aqui para dentro da pasta do OTClient**, aceitando substituir os arquivos.

| Arquivo | O que faz |
|---|---|
| `init.lua` | Nome **FolgaOt** na janela, servidor já configurado (`127.0.0.1`, porta 7171, 8.60), português como idioma padrão e sem baixar arquivos do Tibia moderno |
| `mods/folgaot/` | Na primeira vez que o jogador abre o cliente, liga os gráficos bonitos (luzes, sombras, antialiasing "Smooth Retro", vsync); esconde os painéis vazios e os botões de Discord/YouTube; põe o login no canto para a logo aparecer |
| `data/images/background.png` | Fundo da tela de login do FolgaOt |

Também é preciso colocar o `Tibia.dat` e o `Tibia.spr` do cliente 8.60 em `data/things/860/` (eles não estão aqui porque são do cliente oficial).

**Servidor na internet:** abra o `init.lua` com o Bloco de Notas, troque `127.0.0.1` pelo IP do servidor e distribua a pasta do cliente assim para os jogadores.

**Gráficos:** os padrões só são aplicados uma vez. O jogador pode mudar depois em *Options → Graphics*. Para forçar os padrões de novo em todo mundo, aumente `VERSAO_GRAFICOS` em `mods/folgaot/folgaot.lua`.

O `init.lua` é da versão **4.2** do OTClient Redemption. Com outra versão, use só a pasta `mods/folgaot` e o `background.png`.
