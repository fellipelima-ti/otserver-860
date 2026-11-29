# Cliente FolgaOt (OTClient Redemption 4.2)

## Jeito fácil (tudo automático)

No terminal do Ubuntu, na pasta do servidor:

```bash
sudo ./cliente/montar-cliente.sh
```

Ele monta o OTClient completo em `C:\FolgaOt`: o programa, as pastas `data`/`modules`/`mods`, o visual do FolgaOt e o pacote de sprites com montarias. Depois é só abrir `C:\FolgaOt\otclient_gl_x64.exe`. Para outra pasta: `sudo ./cliente/montar-cliente.sh /mnt/c/OutraPasta`.

## Jeito manual

Esta pasta tem a mesma estrutura do OTClient. **Copie tudo o que está aqui para dentro da pasta do OTClient**, aceitando substituir os arquivos.

| Arquivo | O que faz |
|---|---|
| `init.lua` | Nome **FolgaOt** na janela, servidor já configurado (`127.0.0.1`, porta 7171, 8.60), português como idioma padrão e sem baixar arquivos do Tibia moderno |
| `mods/folgaot/` | Liga as **montarias** (o cliente se identifica como FolgaOt para o servidor). Na primeira vez que o jogador abre o cliente, liga os gráficos bonitos (luzes, sombras, antialiasing "Smooth Retro", vsync); esconde os painéis vazios e os botões de Discord/YouTube; põe o login no canto para a logo aparecer |
| `data/images/background.png` | Fundo da tela de login do FolgaOt |

Também é preciso colocar os arquivos de sprites em `data/things/860/`. Eles não estão aqui por causa do tamanho:

- **Com montarias (recomendado):** baixe o pacote de sprites estendido (8.60 com os desenhos das versões novas, 51 MB): https://github.com/Brunowots/OTClient-V8-Realmap/raw/4bc6262c5e5f24b98638a317ad9f85b1d8977cf0/data/things/860.rar . Abra o `.rar` e copie o `Tibia.dat`, o `Tibia.spr` e o `Tibia.otfi` para `data/things/860/`.
- **Sem montarias:** use o `Tibia.dat` e o `Tibia.spr` do cliente Tibia 8.60 original.

**Servidor na internet:** abra o `init.lua` com o Bloco de Notas, troque `127.0.0.1` pelo IP do servidor e distribua a pasta do cliente assim para os jogadores.

**Gráficos:** os padrões só são aplicados uma vez. O jogador pode mudar depois em *Options → Graphics*. Para forçar os padrões de novo em todo mundo, aumente `VERSAO_GRAFICOS` em `mods/folgaot/folgaot.lua`.

O `init.lua` é da versão **4.2** do OTClient Redemption. Com outra versão, use só a pasta `mods/folgaot` e o `background.png`.
