# PROGRESSO — Última Semente

## RODADA IA DOS INIMIGOS — raízes preditivas, vinhas, Jardineiro (NOVO — não executado na Godot)
- **Raízes no chão** (`Run.spawn_smart_slams`): a 1ª cai onde o Kael VAI estar (`Run.predict_player_pos`, usa `Player.smooth_vel`); as outras cercam esse ponto em volta (uma à frente, cortando a fuga). Usado por Guardião, Jardineiro e Estrutura de Raiz (esta só prevê).
- **Vinhas** (`Player.apply_vines/break_vines`, `scripts/combat/vine_fx.gd`): preso 8 s, 3 de dano/s. Solta com Ruptura (Q) ou Pulso (Espaço). 2+ Brotos agarrados ao mesmo tempo ativam as vinhas; o tapa do Jardineiro também.
- **Jardineiro**: blindado persegue e dá tapa (5 de dano + vinhas); exposto foge, mantém distância e atira com mira preditiva (`Run.lead_point`). Sem dano de contato. Números ajustáveis no Inspector.
- **Minhoca Kaizen**: global continua 4 / 1/3. Na luta do Jardineiro: até 8 e 2/3 de chance (`Enemy.KAIZEN_MAX_GARDENER`, `KAIZEN_CHANCE_GARDENER`).
- **IA geral (rodada 2):** atiradores, Estrutura, Carregador (investida), Minhoca e perseguidores usam mira/interceptação (`Enemy._aim_point`, `Run.lead_point`); atiradores trocam o lado do giro; Esporídeo joga a poça na rota prevista do Kael.
- **Jardineiro blindado:** persegue; a `vine_cast_dist` (400 px) invoca vinhas do chão no Kael (`Run.spawn_vine_trap`, aviso 0,8 s); se prender, dá dash (620 px/s) e bate. Se o Kael escapar das vinhas, volta a perseguir.
- **Arte das vinhas e do buraco (rodada 3):** `tools/gen_vines_pixel.py` gera `assets/art/fx/{vine_trap,vine_burst,vine_bind,mound}.png`. Usados por `VineTrap` (aviso + brotar), `VineFx` (vinhas no Kael) e `Enemy._draw_mound` (5 estágios do buraco, último com brilho e tremor) via `VineArt.tex()`; sem o PNG importado, cai no desenho simples. **Abrir o projeto na Godot uma vez para importar os PNGs.**
- **Validar na Godot:** vinhas soltando com Q e Espaço, tapa, perseguição (165/200 vs 190 do Kael), raízes em volta.


## RODADA GDD 2.0 — Minhoca Kaizen, Parasitas no bolsão, chefe por nível (NOVO — não executado na Godot)
Base: commit `V:0.4`. Edições **cirúrgicas** (nenhum arquivo foi reescrito); validadores do projeto mantêm só os 2 avisos de sempre.
- **Minhoca Kaizen** (`data/enemies/14_minhoca_kaizen.tres`, `comportamento = "minhoca"`, sprite `assets/art/enemies/minhoca.png` + `frames/minhoca.tres`, gerador `tools/gen_minhoca_pixel.py`): cega, ataca qualquer coisa (jogador ou criaturas; não ataca Ninho, chefes, Estruturas nem outras Minhocas). 1ª vítima: prisão de 8 s (1 mordida/s, última com sangramento); depois 30% prisão de 4 s / 70% investida de mordida dupla. Sangramento 2/s por 8 s (`Player.apply_bleed`). Ao matar, absorve 25% do melhor atributo da vítima (era 8%; `Enemy.KAIZEN_ABSORB`) (tetos: 600 de vida, 180 de velocidade). NPCs fogem dela depois da 1ª vítima. **Atravessa os bolsões** (`entra_em_bolsao`). Máx. 4 ao mesmo tempo (`Enemy.KAIZEN_MAX`, suposição minha).
- **Broto Voraz germina:** ao chegar a 360 px do jogador (`parametro_b`), 33% (`parametro_c`) se enterram por 8 s (intocáveis, montinho no chão) e viram Minhoca. Broto invocado por chefe gera Minhoca sem XP/Biomassa.
- **Bolsões:** além do Broto e da Minhoca, **inimigos fortalecidos por um Parasita atravessam a bolha**. Bolha "comprometida" ignora enterrados.
- **Parasita de Sinal:** agora cura 1 vida/s e dá +8% de dano (antes +30% de velocidade e +25% de dano). Não cura chefes.
- **Parasitas no bolsão** (`WaveProfile.parasita_bolsao_*`): com o jogador dentro ou a ≤150 px da bolha, a cada 10 s nasce um bando de 5 (máx. 10 vivos, sem XP/Biomassa) fora da bolha. Ligado em Coração, Infinito, Horda e **Engrenagens (novo perfil `06_engrenagens.tres`, antes dividia o do Jardim)**. Modo Chefes não tem ondas, então não tem Parasitas.
- **Esporídeo** (vida 35, dano 18): rodeia o jogador a 140 px deixando poças. **Casca-Túmulo** dano 25. **Anomalia** dano 15. **Ninho**: após 5 s sem dano cura 1/s.
- **Guardião de Raízes:** invoca Brotos a cada 7 s (fase 2: ×0,7) e agarra/arremessa (280 px, 20 de dano; `Boss.grab_*`; `Player.apply_throw`). **Jardineiro**: invocação a cada 18 s / 9 s (fase 2).
- **Estrutura de Raiz:** dano 5; quando atacada dispara um projétil no jogador (espera 8 s, `Enemy.STRUCT_REACT_CD`).
- **Coração:** se o jogador passa de 460 px (`HeartBoss.leash_radius`) ele para de atacar e cura 8/s (limitado ao teto da etapa).
- **Infinito e Horda:** a cada nível o jogador invoca um chefe (Guardião ou Jardineiro, sorteado) a 330–430 px, um por vez, fila máx. 1; derrotar dá +40 Biomassa e **não** encerra o modo (`FunMode.level_bosses`).
- Tela de derrota ganhou a causa "sangramento".
- `tools/smoke_broto.gd` ampliado (Minhoca, sangramento, arremesso, germinação, Parasita, Estrutura, chefe por nível). **Rodar na Godot:** `smoke_broto.gd` e `smoke_test.gd`.
- Contradições do GDD 2.0 e suposições: ver `LEIA-ME_ATUALIZACAO_GDD2.md`.

## MEDIÇÃO REAL (foto do usuário, Batata, menu de nível aberto, início da expedição)
FPS 30 (35,5 ms) • lógica 30 Hz • **RAM 55 MB (pico 55)** • Texturas 31 MB • Vídeo 45 MB • 808 nós • 150 draw calls. Memória OK para a meta. Falta medir EM COMBATE, com limite de FPS "Sem limite" e VSync desligado, para ver a capacidade real (F3 agora fica no canto inferior direito e mostra física, inimigos, projéteis).

## RODADA 3 — conferência do zip__2_
- Conferido: o zip enviado = minha versão + `.uid` gerados pela Godot. Sobrou `project.godot`/`PROGRESSO.md` soltos na pasta de fora (`game-jam-ultima-semente/`): apagar (o projeto real é `ultima_semente/`).
- Medido por script: cada expedição referencia ~12 MB de texturas (arena 4,7 é a maior); o MENU referencia 16,6 MB. Texturas não são o gargalo; reduzi-las não ajuda: o custo no jogo é CPU (inimigos, nós, y-sort).
- Batata agora também: decoração do chão a 25% (baixa 50%) e libera a imagem `Terrain` oculta (~2,3 MB).
- Se a opção estiver em "Automática", o jogo começa em **Média**: escolher "Batata" manualmente.

## MEMÓRIA / PC MUITO FRACO (rodada 2 — não executado na Godot)
- **Falha achada:** `main.tscn` referenciava todas as cenas de expedição (7 mapas+chefes) e menus: tudo ficava carregado na RAM a sessão inteira. Agora `main.gd` guarda só **caminhos** e carrega sob demanda (`_inst()` / `load()`); ao sair da expedição as texturas do mapa são liberadas.
- Batata/Baixa: render fixo em 1280×720 (`CONTENT_SCALE_MODE_VIEWPORT`), `max_physics_steps_per_frame=2` (evita espiral de lentidão), menu sem os 3 fundos parallax (~11 MB) e sem animar o logo (Batata). `[audio] mix_rate=22050` (todos os SFX já são 22 kHz).
- **F3** mostra FPS, ms/quadro, RAM do jogo, memória de texturas, nós e draw calls (`scripts/core/perf_overlay.gd`).
- Texturas: ~39 MB se TUDO fosse carregado (maiores: logo_anim 5,2; arena 4,7; menu_bg×3 11; coração 3,1; terrenos 2×2,3). Sem texturas de lado a lado por expedição, o consumo por mapa fica em ~10–20 MB.
- **Realidade:** o motor Godot sozinho usa ~80–150 MB. "Menos de 500 MB" para a máquina inteira (SO incluso) só é viável com Linux leve/Windows 7 e exportação **nativa release**; no navegador ou Windows 10 não cabe. Medir com F3 + Gerenciador de Tarefas.

## QUALIDADE, RESOLUÇÃO E MODO BATATA (NOVO — não executado na Godot)
**Configurações > Qualidade gráfica:** Automática (padrão), Batata, Baixa, Média, Alta; **Resolução da janela** (1280×720 … 640×360; desktop), **Limite de FPS** (30/60/sem limite), **Tela cheia** e **VSync**. Tudo salvo em `settings` (`quality`, `resolution`, `fps_cap`, `fullscreen`, `vsync`; saneado no `SaveManager`).
- `scripts/core/quality.gd` (novo): presets em `PRESETS` (edite para balancear): teto de inimigos (×0,45 a ×1), limite de efeitos/projéteis/coletáveis, redesenho a cada N quadros, lógica a 30 Hz na Batata, sombras, vinhetas, taxa do HUD, música, canais de SFX, distância de descarte.
- **Automática** (`GameManager._process`): começa em Média e desce um nível se o FPS ficar abaixo de 45 (25 com cap de 30) por 5 s seguidos; nunca sobe sozinha; avisa no jogo.
- Otimizações: inimigos/coletáveis/zonas só redesenham perto da tela; HUD com taxa limitada; **inimigos presos longe do jogador (>1000–1800 px) somem em silêncio** (antes ocupavam o teto de surgimento); projéteis testam o **segmento** percorrido (não atravessam alvos com FPS baixo/30 Hz); `SpawnDirector.hard_limit()` respeita a qualidade; música desliga na Batata.
- **Atenção:** menos inimigos nas qualidades baixas = jogo mais fácil e menos XP/Biomassa por minuto.
- **Falta validar na Godot:** `smoke_test.gd` (novo bloco no quadro 8); abrir Configurações e testar cada opção (inclusive no navegador: tela cheia só por clique; resolução fica desativada); medir FPS em PC fraco/navegador; sentir se a Batata ficou jogável. Não há escala de renderização real (só tamanho da janela) — próximo passo possível: `content_scale_mode=VIEWPORT` com base menor, exige ajustar layouts de UI.
- Validadores: `run_checks.py` mantém só os 2 avisos que já existiam (pasta `.godot` no pacote; falso positivo de lambda em `pause_menu.gd`).

## BROTO VORAZ + bolsões de ar + chefes que invocam (NOVO — não executado na Godot)
**Substitui o experimento anterior de "bolha aberta"** (os arquivos foram refeitos a partir do original; não sobra `safe_sealed`).
**Regra dos bolsões:** a bolha continua selada para TODOS os inimigos normais (inclusive cuspes e esporos). **Só o Broto Voraz atravessa** (`EnemyData.entra_em_bolsao`).
**Broto Voraz** (`data/enemies/13_broto_voraz.tres`, sprite em `assets/art/enemies/broto.png`, gerado por `tools/gen_broto_pixel.py`):
- 8 de vida (1 espinho), velocidade 118, raio 7, em BANDOS de 5–8 (`grupo_min/max`), no máx. 28 vivos (`max_vivos`), vida das ondas limitada a ×1,6 (`limite_escala_vida`).
- Ao tocar o Kael, **agarra e o prende por 0,8 s** (`parametro_a`) com dano contínuo 2,5/s cada (`dano`). Depois de soltar, espera 2,5 s (`intervalo_ataque`) para agarrar de novo.
- Soltam o Kael: matar os Brotos, **Ruptura Celular (Q)**, ou o tempo acabar. Depois de solto, 1,5 s de imunidade a novas agarradas (`Player.latch_grace`; metade disso se solto matando) para evitar prisão eterna.
- Invocado por chefe: não rende XP nem Biomassa (sem farm). Nas ondas: 1 XP, sem Biomassa.
**Onde aparece:** Infinito, Horda, Engrenagens e Chefes (Diversão) e, na História, **Santuário (Jardim) e Coração**. A Floresta (fase 1) fica sem Brotos e com bolsões 100% seguros.
**Pressão no bolsão:** `WaveProfile.bolsao_intervalo/bolsao_bando` — com o Kael dentro de uma bolha, a cada N s um bando de Brotos vai atrás dele (Jardim 9 s/5, Coração 9 s/6, Infinito 8 s/6, Horda 6 s/7; Floresta desligado). Com Broto dentro da bolha, a recarga de O2 cai para 30% (`OxygenManager.contested_recharge`) e o HUD avisa.
**Chefes:** `Boss._pattern_summon` agora invoca Brotos (Guardião, Jardineiro e Coração): 8 na fase 1, 12 na 2 (+2 por fase extra), teto 24 vivos (`pack_phase1/2`, `summon_cap` no Inspector). O Jardineiro passou a invocar também na fase 1 (a cada 26 s; fase 2 a cada 18 s).
**Pesos nas ondas** (`data/waves`): Jardim/Coração a partir de "Ameaça crescente" (4→8), Infinito 4→8, Horda 6→12 (cada sorteio vira um bando).
**Testes:** `tools/smoke_broto.gd` (novo): larva barrada × Broto entra, agarrar, soltar por morte e por Ruptura, `max_vivos`, sem XP nos invocados, chefe invocando, bando no bolsão.
**Falta validar na Godot:** rodar `smoke_broto.gd`, `smoke_fun.gd`, `smoke_test.gd`; abrir o projeto uma vez para a Godot importar `broto.png`. Sentir o balanço: se prender demais, aumente `latch_grace`/`intervalo_ataque`; se for pouco, `bolsao_bando`/pesos.

### Próximos passos
1. **Lacerador**: inimigo rápido com DOIS dashes (marca → dash 1 → pausa curta → mira de novo → dash 2 → recuperação).
2. Rever contagem total de inimigos da Horda/Infinito depois de jogar com os Brotos.
3. Chefes: ajustar vida/ritmo depois de testar com os bandos.

---
## Modos de DIVERSÃO (NOVO — não executado na Godot)
Menu: Jogar -> Diversão lista 4 modos jogáveis (com recorde ao lado). Fora da história: **não dão Núcleos, não liberam fases e não mexem nas estatísticas da campanha**;
guardam só recordes próprios (`SaveManager.record_fun_run` / `fun_stats`, chave `fun` no save, aditiva e saneada).
- **Infinito** (`fun_infinite_run.tscn`, mapa da Floresta): sem chefe; perfil de ondas `04_infinito.tres` (pressão cresce por 50 min: até 80 inimigos, vida inimiga até x4, até 5 elites).
  Termina ao morrer ou extraindo na nave (após 10:00). Marcos de 5 min. Pontos = criaturas x10 + segundos x2 + níveis.
- **Horda** (`fun_horde_run.tscn`, mapa do Coração): sobreviva 10:00 a hordas; perfil `05_horda.tres` (35 -> 90 inimigos, lotes de 3 a 6, intervalo 0,45 -> 0,25 s). Sem nave. Se pesar no navegador, baixe `limite_maximo`.
- **Engrenagens** (`fun_gears_run.tscn`, `gears_map.tscn`): o Jardim com 12 engrenagens (mecanismos de 12 s cada, ondas com teto de crescimento 2x). Vence ao ativar as 12.
- **Chefes** (`fun_bosses_run.tscn`, `arena_map.tscn`): Guardião -> Jardineiro -> Coração em sequência, sem ondas. Entre lutas: +50% de vida, oxigênio cheio, +40 Biomassa e 12 s para repor no Posto da Arena (terminal de suprimentos). A decisão do Coração é resolvida sozinha.
- Código: `scripts/world/fun_mode.gd` (nó World/FunMode; regras, pontuação, objetivo, resumo), `run.gd` ganhou `game_mode` (story/infinite/horde/gears/bosses), `spawn_boss(id)` e ganchos
  (sem Núcleos/claims/decisão fora da história). Resultado: `fun_result_screen` (pontuação, recordes, "NOVO RECORDE!", jogar de novo). Mapa M com título por modo.
- Ferramentas: `tools/build_fun_modes.py` (gera as 4 cenas), `tools/build_maps.py` (agora também gears_map e arena_map; mapas da história idênticos), `check_map_layout.py` cobre os 5 mapas,
  `tools/smoke_fun.gd` (rode na Godot: percorre os 4 modos, vitória/derrota, recordes e campanha intacta).
- **Falta validar na Godot:** `godot --headless --path . --import` e `-s res://tools/smoke_fun.gd`; sentir a dificuldade (Horda e Infinito) e o desempenho do navegador.

## Novo fluxo de menus (NOVO — não executado na Godot)
- Menu principal: "Nova Expedição" virou **Jogar**; os botões Santuário e Coração saíram do menu principal.
- **Jogar** abre `ModeMenu` (tela de lista reutilizável: `scripts/ui/mode_menu.gd` + `scenes/ui/mode_menu.tscn`) com **Modo História**, **Diversão** e **Voltar** (Esc/B também voltam).
- **Modo História** lista todas as fases: 1 Floresta do Despertar (tela de preparação -> expedição), 2 Santuário do Último Jardim e 3 Coração de Nymara
  (bloqueados com a dica de como liberar; usam `SaveManager.is_garden_unlocked()` / `is_heart_unlocked()`).
- **Diversão**: 4 modos planejados aparecem desabilitados como "em breve": Infinito, Horda (muitos inimigos), Engrenagens (muitos mecanismos), Chefes. Falta implementar.
- `main.gd`: `_show_play_menu`, `_show_story_menu`, `_show_fun_menu`; novo export `mode_menu_scene` em `main.tscn`. `smoke_test.gd` testa o ModeMenu.

## Correção do fim precoce do Coração + rajada mais difícil (NOVO — não executado na Godot)
- **Bug:** a luta final terminava com o Coração ainda com vida (`DECISION_AT = 12%` abria a decisão da Última Semente). Agora `HeartBoss.die()`
  é quem decide: golpe fatal na etapa 3 -> a Rede se rende (vida fica em 1 até a escolha) e abre a decisão; nenhuma outra condição encerra a luta.
- **Bug relacionado:** `die()` durante a etapa 2 jogava a vida de 66% para 12% (pulava vida do chefe). Agora a vida fica em 66% na etapa 2.
- **Dificuldade (etapa 3):** a rajada em anel acelera conforme o Coração enfraquece (`@export` em `heart_boss.gd`, grupo "Rajada em anel"):
  intervalo 3,4 s -> 1,5 s, projéteis por anel 12 -> 20, velocidade 230 -> 310, e a partir de 40% de progresso cada rajada ganha um segundo anel defasado (eco de 0,4 s).
  Antes: 10 projéteis a 210 de velocidade a cada 5 s. Ajuste os números no Inspector se ficar demais.
- **Varredura nos modos:** Guardião (região) e Jardineiro só terminam com a vida em 0 (as fases a 50% são só mudança de padrão); `end_run("victory")` do Coração
  só ocorre depois da escolha final; nenhum outro gatilho de vitória ou fim encontrado.
- `smoke_heart.gd` ganhou 5 checagens (50% e 12% não encerram, golpe fatal na etapa 2 não pula vida, rajada mais frequente e com projéteis mínimos).

## Mundo em pixel art + mapas próprios do Santuário e do Coração (NOVO — não executado na Godot)
**Arte** (`tools/gen_world_pixel.py`, mesmo kit pix.py/ui_pal.py dos outros geradores; rode de novo para regerar):
- `trees.png` (4 árvores distintas: copa larga, pinheiro, retorcida bioluminescente, baobá), `crystals.png` (prismas pontudos, violeta/ciano/rosa),
  `pillars.png` (colunas dos Arquitetos com musgo, runa e uma quebrada).
- Props NOVOS: `planters.png` e `capsules.png` (estufa), `roots.png` e `bulbs.png` (Coração) + cenas `planter/capsule/root_mass/bulb.tscn`
  (mesmo script `obstacle.gd`; nenhum código novo).
- Chão: `tileset_<bioma>.png` agora com 6 biomas (floresta, bacia, santuario, jardim, **estufa, nucleo**), sem emendas, variantes com o mesmo brilho.
  `ground_tileset.tres` tem 6 fontes (`tools/build_tileset.py`). Decoração: `decor.png`, `decor_estufa.png`, `decor_nucleo.png`.
- Muralhas: `wall_raizes.png` / `wall_raizes_v.png` (TextureRect em repetição) nos 3 mapas, no lugar dos retângulos roxos lisos.
- `GroundPainter` pinta **trilhas** (linha 1 do tileset) ligando estações, terminais, ruínas, mecanismos e a arena (`paint_trails`, `trail_half_width`).
**Mapas** (`tools/build_maps.py` escreve `garden_map.tscn` e `heart_map.tscn`; semente fixa, regras de exclusão):
- Santuário do Último Jardim: deixou de ser cópia da Floresta. Eclusa (SO) -> Estufas Esquecidas (fileiras de vasos, paredes de cápsulas)
  -> Jardim Suspenso (colunata, 2 zonas contaminadas, 3 mecanismos em círculos de pilares) -> muralha + Barreira (centro) -> Câmara do Jardineiro (faixa norte inteira).
- Coração de Nymara: 3 regiões (Câmara de Acesso, Raízes Profundas, Núcleo das Raízes); 3 cortinas de raízes ondulantes com passagens em zigue-zague
  marcadas por bulbos; arena a leste (2750,1300) cercada de cristais e bulbos. O portão fantasma foi para fora do mundo (já aberto).
- Mapa em tela cheia (M) por fase: título e legenda próprios, regiões com borda, nome do chefe legível (16 px, antes 8), estruturas do Núcleo em vermelho,
  barreira só quando existe (no Coração aparecia um retângulo verde fora do painel).
- `garden_run.tscn`: jogador nasce em (400,1970). `smoke_garden.gd` ajustado (região inicial e posição do chefe).
**Análise geral (sem Godot):** `python3 tools/run_checks.py` agora roda também
- `check_map_layout.py`: sobreposição de obstáculos, itens em cima de estações/interativos/caches/arena/muralhas e **alcançabilidade** por flood-fill
  (portão fechado e aberto) nos 3 mapas;
- `check_art.py`: tamanhos x manifest, sprites cortados na borda, halos cortados, decoração cortada, tiles sem emenda, variantes repetidas, brilho desigual.
- Problemas reais que a análise achou e foram corrigidos: topo do pinheiro e raízes sem contorno (encostavam na borda), halos de brilho cortados retos,
  4 itens de decoração cortados, pedras dos cristais saindo do quadro, variantes de trilha com brilho desigual.
- `tools/render_map_preview.py` gera `docs/previews/mapa_{world,garden,heart}.png` (aproximação do que a Godot desenha).
**Falta validar na Godot:** rodar `--import` e os 3 smoke tests; conferir se a escala dos props (raio/20) e o contraste do chão agradam; desempenho do Coração (261 obstáculos).

## Pausa com cursor + sprites dos inimigos redesenhados
- **Cursor na pausa:** a retícula ficava no mundo (que para na pausa), então não devolvia o cursor do sistema. `AimReticle` agora roda com `PROCESS_MODE_ALWAYS`: o cursor aparece ao pausar/abrir loja/menu e some ao despausar.
- **Inimigos redesenhados** (pixel art à mão, mesma folha/animações/tamanhos do manifest; nenhuma cena ou `.tres` mudou): Larva-Fértil (lagarta segmentada), Cortarraiz (fera com crista de casca), Flor de Ruptura (flor carnívora com dentes), Esporídeo (cogumelo ambulante), Parasita de Sinal (água-viva com antena), Casca-Túmulo (casco de pedra com rachaduras âmbar), Anomalia (massa carmesim com espinhos de cristal), Ninho (casulos sobre raízes), Guardião de Raízes (golem de madeira com núcleo), Jardineiro Vazio (drone jardineiro com escudo hexagonal / núcleo exposto), Coração de Nymara (órgão escuro com costelas de pedra e coroa de tentáculos), Estrutura (pilar com cristal) e as 4 auras de elite.
- Mortes: dissolução em esporos/fagulhas por dithering; dano: flash branco com recuo.
- Geradores: `tools/creat.py`, `gen_enemies_pixel.py`, `gen_bosses_pixel.py` (o `gen_art.py` antigo não sobrescreve mais `enemies/` se rodado com a proteção — use `FORCE_LEGACY_UI=1` só para `ui/` e `fx/`; para inimigos rode os novos).
- Prévia: `docs/previews/inimigos.png`.
- **NÃO testado na Godot.** Conferir: tamanho aparente (o código escala pelo raio do inimigo), o escudo do Jardineiro (cobre o corpo), e se o Coração/Guardião cabem bem na arena.
- Ainda no estilo antigo: sprites do Kael (já bons), árvores/cristais/pilares/terreno e tiles do mundo.

## Sliders, mira em pixel e logo animado
- **Sliders de volume:** a trilha não aparecia porque o estilo da trilha tinha margem interna 0 (a Godot desenha altura 0). Corrigido: trilha no estilo das barras de vida, **preenchimento com ponta brilhante que marca o nível**, **5 marcas de graduação (início, 25%, 50%, 75%, fim)** e a porcentagem no título ("Volume da música — 70%").
- **Mira em pixel (`AimReticle`):** retícula de 4 frames que segue o mouse (cursor do sistema escondido só durante a partida); com controle aparece na direção da mira; quando a arma automática trava num inimigo (`Player.aim_target`) ela desliza até ele e vira a versão dourada com pontos orbitando. Em pausa/loja/menus volta o cursor normal.
- **Logo animado:** `logo_anim.png` (24 quadros, 12 fps): brilho que varre as letras, cintilâncias em estrela, raízes balançando e a semente pulsando. Com "Reduzir tremor e efeitos" fica parado.
- Smoke test: confere a retícula na partida.
- Pendente de teste na Godot: textura do logo tem 480x2688 (ok em desktop; em navegadores muito antigos o limite pode ser 2048); mira com mouse escondido no navegador (conferir ao perder foco).

## Refação visual: interface, menus, tiros e bolhas (pixel art de verdade)
**Problema:** a UI antiga era vetor reduzido (cantos arredondados, bolinhas, círculos concêntricos, fonte padrão), com cara de IA.
**Feito** (tudo gerado à mão, pixel a pixel, sem suavização; paleta etérea turquesa/violeta com rampas de matiz deslocado):
- **Fonte pixel própria** `assets/art/ui/pixel.ttf` (5x7, maiúsculas/minúsculas, acentos pt-BR, símbolos). Tamanhos nítidos: 16/24/32/48 (as cenas foram quantizadas para esses). Tema, HUD, mundo e mapa usam `UIKit.font()`.
- **Tema novo** `ui/game_theme.tres` (gerado por `tools/build_theme.py`): painéis com moldura dupla e joias nos cantos (modal, carta, evolução dourada, adquirida verde, chefe violeta, HUD com colchetes), botões chanfrados (normal/hover/pressed/disabled/foco), barras (vida/O2/XP/chefe), sliders, checkboxes, scrollbars, abas e separadores com ornamento. Antes sliders/checkbox/abas usavam o visual padrão da Godot (CheckBox herdava o estilo de botão).
- **Ícones** (12, sem moldura), **marcas do mapa** (ninho, ruína, estação, cache, jogador), seta-guia, **cursor do mouse** pixel, **vinhetas** de O2/dano em pontilhado 320x180, **logo** com letras biseladas e raízes.
- **Fundo do menu** em 3 camadas de parallax (céu com orbe e anel, aurora, cordilheiras com névoa pontilhada, árvores, ruína, folhagem e cogumelos brilhantes). Esporos do menu agora são quadrados pixel.
- **Efeitos**: tiros (espinho, **cuspe/bolha magenta** dos inimigos, dardo, estilhaço), muzzle, burst, explosão, anel, aviso de raiz (slam), **zona de esporos com bolhas**, biomassa/cache/núcleo, isca, escudo, sombra e partícula. Mesmos tamanhos de frame: nenhuma cena/`.tres` mudou.
- Mapa em tela cheia usa as marcas pixel e o painel do tema.
- Geradores: `tools/pix.py` (kit), `gen_ui_font.py`, `gen_ui_kit.py`, `gen_ui_icons.py`, `gen_menu_bg.py`, `gen_fx_pixel.py`, `build_theme.py`. O `gen_art.py` antigo não sobrescreve mais `ui/` e `fx/` (use FORCE_LEGACY_UI=1 se quiser).
- Prévias montadas em Python em `docs/previews/` (não são capturas do jogo).
**NÃO testado na Godot.** Conferir ao abrir: (1) o import da fonte (antialiasing/hinting desligados); (2) textos que passaram de 18 para 16 px de pixel-font podem ocupar mais largura em painéis estreitos; (3) HUD/loja/laboratório ainda não vistos em tela real; (4) cursor do mouse aparece também na partida.
**Falta/ideias:** retícula de mira em pixel durante a partida; animar o logo; sprites dos inimigos/mundo não foram mexidos nesta etapa.

## Controle (gamepad) — ligações completas
Mover: analógico esquerdo / D-pad · **Mirar: analógico direito (novo)** · A ou **RT** Pulso de Raízes · RB ou **R3** Ruptura · Y ou **LT** Nuvem de Esporos · X Pulso de Emergência · B interagir (segurar para extrair) · Back mapa · Start pausa.
- Novas ações `aim_left/right/up/down` (eixos 2 e 3) no Input Map; `player.gd` usa o analógico direito para a direção do Kael/arma.
- Textos do HUD, tela de preparação, mapa e prompts mostram os botões do controle (A, RB, Y, X, B, Back, Start) quando o último dispositivo usado foi o controle (`GameManager.using_pad`, `key_text`, `pause_text`). A tela de remapeamento continua mostrando o teclado.
- `smoke_test.gd` confere que todas as 15 ações têm evento de controle.
- Falta: remapear botões do controle na tela de configurações. NÃO testado com controle real.

## Correção: profundidade e rotação do Kael (pós-F8a)
**Causa:** a folha `player_sheet` já tinha frente/costas/perfil (`idle_down`, `walk_up`, `dash_side`...), mas o `player.gd` ainda pedia `idle/walk/hurt/dash`, que não existem; nenhuma animação tocava e o Kael nunca virava.
**Feito**
- `player.gd`: vista escolhida pela mira (com histerese): frente/costas/perfil (espelhado para a esquerda); animações `idle|walk|hurt|dash` + `_down|_up|_side`. Sem alvo e com o mouse parado, o Kael olha para onde anda (toque/gamepad). Nova arma (`Weapon`, `weapon.png`) que gira de verdade para a mira e passa atrás do corpo quando ele está de costas.
- `player.tscn`: nó `Weapon`, `autoplay = idle_down`, sombra com `z_index = -1`.
- Profundidade (Y-sort): `Run._setup_depth()` ordena Kael, inimigos, árvores/cristais/pilares, caches, ruínas/terminais, ninhos e biomassa pelo Y (quem está ao sul aparece na frente). Chão, regiões, zonas, estações, arena, muralhas e sombras ficam embaixo; projéteis, efeitos e setas em cima. A nave fica no chão. Vale para Floresta, Jardim e Coração.
- Corpo morto dos inimigos entra na mesma ordenação (`enemy.gd`).
- `smoke_test.gd`: 3 checagens novas (animações direcionais, arma, Y-sort).
**Assets conferidos:** 480 referências `res://` (1 falso positivo de texto), tamanhos de PNG coerentes com os `.tres`.
**NÃO testado na Godot.** Ajustes finos prováveis: `FOOT` em `obstacle.gd` e a posição do pé (sombra em y=12 no Kael) para o ponto de troca de frente/atrás; posição/offset da arma.


## Refatoração (docs/PROMPT_REFATORACAO_COMPLETA.md)

### F0 — Base e empacotamento: CONCLUÍDA (estática)
**Implementado**
- `project.godot`: seção `[input]` com as 10 ações (`move_*`, `skill_1`, `skill_2`, `use_pulse`, `interact`, `map`, `pause`) e `[layer_names]` das camadas de física 2D (1 mundo, 2 jogador, 3 inimigo, 4 projetil_jogador, 5 projetil_inimigo, 6 coletavel, 7 interativo, 8 zona).
- `game_manager.gd`: removido o dicionário `ACTIONS`; as teclas padrão são lidas do Input Map no `_ready` (`_read_defaults`). O remapeamento continua igual, mas agora salva **só as diferenças** (entradas iguais ao padrão são descartadas).
- `tools/validate_scenes.py`: novas checagens (ações do Input Map, nomes das camadas, autoloads, arquivos obrigatórios, ausência de `.godot/`).
- Checklist de empacotamento verificado: `ui/game_theme.tres`, `assets/world/*.png`, `icon.svg`, `.gitignore` presentes; sem `.godot/`.

**Testado:** `validate_scenes.py` no zip extraído em pasta limpa (45 cenas, 0 problemas).
**NÃO testado (Godot não roda aqui):** abertura no editor, `--import`, `smoke_test.gd`, `smoke_garden.gd`, remapeamento em jogo.
**Observação:** as camadas só foram *nomeadas*; os valores de `collision_layer/mask` das entidades (hoje 1/2/4) seguem iguais e já batem com os nomes (1 mundo, 2 jogador, 3 inimigo). Projéteis/zonas ganham suas camadas nas fases F3–F5.

**Para testar no editor:** abrir o projeto; conferir em Projeto > Configurações > Mapa de Entrada as 10 ações; em Camadas, os 8 nomes; rodar o jogo e remapear uma tecla em Configurações > Controles; rodar os dois smoke tests e colar o console aqui.

**Próxima fase:** F1 — pipeline de arte/áudio (`tools/gen_art.py`, `gen_audio.py`, `palette.json`, preview das folhas).

### F1 — Pipeline de arte e áudio: CONCLUÍDA (gerada e inspecionada; não importada na Godot)
**Implementado**
- `tools/palette.json` (paleta central), `tools/gen_art.py` (determinístico, Pillow+numpy), `tools/gen_audio.py` (numpy).
- 69 PNGs em `assets/art/{player,enemies,fx,world,ui}` seguindo a lista da seção 4 do prompt: Kael, espinhos de mutação, companheiro, 8 inimigos, Anomalia + auras (4 modificadores), Ninho, Guardião, Jardineiro, projéteis, anel/faíscas/explosão/escudo/telégrafo/isca/esporos, coletáveis, árvores/cristais/pilares, estação, terminal, nave, ruína, mecanismo, portão, arena, névoa contaminada, decoração, 4 tilesets (grade 4×5 de tiles 32 px: chão, trilha, pedra, contaminado, muralha), painéis 9-patch, botões, barras, vinhetas, ícones (12), logo, fundo do menu (3 camadas), setas e marcadores de mapa.
- `assets/art/manifest.json`: tamanho de frame e animações (linha, nº de frames, fps, loop) de cada sheet; base para montar os `SpriteFrames` (F4/F5).
- `tools/preview_sheets.png`: contact sheet de tudo.
- 25 SFX (os 20 originais + `step`, `gate_open`, `mechanism`, `shield`, `heal`) e 2 músicas em `assets/audio/{sfx,music}` (loops de 8 s, 8 kHz).
- Para trocar arte/áudio: substitua o arquivo mantendo nome, tamanho de frame e layout (uma animação por linha).

**Limitações assumidas (honestas)**
- Arte procedural: coerente e funcional, não arte de estúdio. Nada ainda usa esses arquivos: as cenas continuam com `_draw()` até F3–F6.
- Jogador só tem a vista lateral (direita; espelhar com `flip_h`). Cima/baixo ficam para depois, se você quiser.
- Os tilesets são grades de tiles; os *terrain sets* (autotile) e o `bake_tilemap.gd` entram na F3.
- Logo precisa de fonte TTF no sistema que gera (DejaVu/Liberation); sem ela sai sem acento.
- Música: arquivos .wav ainda sem marcação de loop; configurar na importação/F7.

**Para testar:** `python3 tools/gen_art.py && python3 tools/gen_audio.py`; abrir `tools/preview_sheets.png`; abrir o projeto na Godot e deixar importar (conferir que os PNGs ficam nítidos, filtro nearest).
**Próxima fase:** F3 — mundo (TileMap, props, estações, zonas, portão, arena, interativos e coletáveis como cenas), conforme a ordem de prioridade do prompt (F0 → F1 → F3 → F4 → F5 → F6 → F2 → F7 → F8 → F9).

### F3 — Mundo com a arte nova: IMPLEMENTADA (não executada na Godot)
**Feito**
- `tools/build_spriteframes.py` → 28 `SpriteFrames` em `assets/art/frames/` (a partir do manifest); `tools/build_tileset.py` → `assets/art/world/ground_tileset.tres` (4 fontes: floresta, bacia, santuário, jardim).
- Novo `scripts/world/ground_painter.gd` (nó `Ground`, `TileMapLayer`, nos dois mapas): pinta o chão ao iniciar (bioma por região, pedra por ruído, tile contaminado dentro das zonas hostis) e espalha decoração sem pisar em obstáculos, estações ou zonas hostis. O sprite `Terrain` antigo fica só como guia no editor e é escondido em jogo.
- Árvores, cristais e pilares (variante por posição, escala pelo raio), estações (anel animado), terminal/nave/ruína/mecanismo (`Interactable`, mecanismo troca para "active" ao ativar, ruína escurece depois de lida), portão (fechado → abrindo → aberto), arena do chefe, névoa nas zonas hostis e biomassa/caches agora usam sprites. `draw_placeholder = false` nas cenas; os desenhos de reserva continuam no código (ligue o flag para voltar).
- Dicas visuais mantidas (anel do Sentido Biológico, raio do mecanismo, rótulos das estações e das zonas).
- `smoke_test.gd`: 2 checagens novas (chão pintado, decoração).

**Não testado:** tudo que depende da Godot (importação dos PNGs, tiles aparecendo, escalas/posições dos pés, animação do portão). Prováveis ajustes finos: posição vertical dos sprites (`FOOT` em `obstacle.gd`, `_setup_sprite` em `interactable.gd`), tamanho das árvores, tom da névoa.
**Para testar:** abrir o projeto, deixar importar, `--import`, rodar `smoke_test.gd` e `smoke_garden.gd`, jogar uma expedição e olhar o mapa (tecla M) e o Santuário.
**Limitações:** bordas entre biomas são retas (sem transição); não há trilhas pintadas; paredes (muralhas) ainda usam o ColorRect antigo; ordenação em Y (árvore na frente do jogador) não foi feita.
**Próxima fase:** F4 — Kael e a arma/efeitos com sprites (player, espinhos, companheiro, pulso/ruptura, escudo).

### F4 — Kael, arma e efeitos com sprites: IMPLEMENTADA (não executada na Godot)
**Feito**
- `player.tscn`: nós `Shadow`, `Spines`, `Sprite` (idle/walk/hurt/dash), `ShieldFx`, `Companions`; `player.gd` ganhou `_process` só visual (animação por estado, espelhamento pela mira, pisca na invulnerabilidade, espinhos de mutação por contagem, escudo, companheiros como sprites com animação de ataque, pose de morte). Lógica de jogo (física, dano, habilidades) intocada.
- Projéteis (espinho / cuspe / estilhaço, rotacionados, veneno em verde-amarelo), anéis e faíscas (`Fx` com sprites tingidos pela cor pedida), isca, zona de esporos (escala pelo raio, some no fim) e telégrafo do golpe do Guardião (círculo + preenchimento crescente) usam a arte nova. O texto flutuante continua desenhado.
- `draw_placeholder = false` nas cenas; os desenhos antigos seguem no código como reserva.
- `smoke_test.gd`: checagem "Kael com sprite".

**Não testado (precisa da Godot):** alinhamento do pé do Kael com a colisão, tamanho dos projéteis, aparência dos anéis (textura branca tingida), `animation_finished` do companheiro.
**Limitações:** só vista lateral (espelhada); a arma é parte do desenho do Kael, então a mira vertical não gira o braço; sem animação de ruptura além do esticar do frame.
**Próxima fase:** F5 — inimigos e chefes com sprites (larva, cortarraiz, flor, casca, esporídeo, parasita, Anomalia + auras, Ninho, Guardião, Jardineiro).

### F5 — Inimigos e chefes com sprites: IMPLEMENTADA (não executada na Godot)
**Feito**
- `EnemyData.frames` (novo `@export SpriteFrames`) nos 10 `.tres` de `data/enemies/` (larva, cortarraiz, flor, casca, esporídeo, parasita, Anomalia, Ninho, Guardião, Jardineiro). `enemy.tscn` ganhou `Shadow`, `Sprite` e `Aura`; Guardião e Jardineiro herdam.
- `enemy.gd`: `_apply_frames()` (escala pelo raio, pé alinhado), `_process` só visual (anda/parado/investida do Cortarraiz por `mode`/hurt, espelha para o jogador, tingimento por dano, buff do Parasita, raiz e veneno), `play_event()` para tiro, esporos, pulso, invocação do Ninho, golpe e invocação do Guardião, fase 2, tiros e raízes do Jardineiro (`_base_anim` do Jardineiro alterna blindado/exposto) e `_spawn_death_visual()` (a animação de morte toca numa cópia visual, porque o inimigo some na hora). A Anomalia mostra a aura do modificador.
- Barras de vida, rótulo/anel de elite, status e textos da Consciência da Rede continuam desenhados; só o corpo foi trocado (`draw_placeholder = false`, reserva mantida).
- `smoke_test.gd`: confere que os ninhos têm sprite.

**Não testado (precisa da Godot):** escala/pé de cada criatura (regra: raio / (0,3 × largura do frame)), brilho de dano (modulate > 1 pode clampar no renderer Compatibility), duração das animações de evento, nitidez do Guardião (96 px) em escala 1,18.
**Limitações:** só vista lateral/espelho; sem animação de "andar" para Flor e Ninho (ficam em idle); a morte não herda o brilho de dano.
**Próxima fase:** F6 — interface: HUD, menus, loja, laboratório, mapa, pausa com painéis/botões/ícones/barras/vinhetas novos e fundo do menu em camadas. Depois F2, F7, F8, F9.

### F9 (parcial, sem Godot) — QA e Web
- `docs/QA_CHECKLIST.md` (testes manuais por área), `export_presets.cfg` (preset Web sem threads), README atualizado, `tools/run_checks.py` (validate_scenes + lint_gd + lint_syntax) e `tools/lint_syntax.py` (checagem estrutural via parser do Python; falso positivo conhecido: lambda com atribuição em `pause_menu.gd`).
- **Pendente:** executar tudo na Godot, medir FPS/memória no navegador, ajustar balanceamento com base nos testes.

### Erros de carga reportados (ShopManager / ShopMenu / BiomassPickup)
- Reconstruído `shop_manager.gd` (duplicata de `buy_item`); trocadas lambdas de várias linhas/com argumentos extras por métodos nomeados (`audio_manager.gd`, `player.gd`, `game_data.gd`, `main_menu_screen.gd`) para eliminar qualquer dúvida de sintaxe.
- `lint_gd.py` e `validate_scenes.py` passam, mas só a Godot confirma. Novo `tools/check_scripts.py` roda a Godot (`--check-only`) em cada script e imprime o erro com arquivo e linha.
- Se persistir: fechar a Godot, apagar a pasta `.godot/` do projeto (cache de classes) e abrir de novo; depois enviar as linhas completas do painel Saída (formato `res://...gd:LINHA - Parse Error: ...`).

### Correção F8a (erro "Could not parse global class ShopManager")
- Causa: ao migrar a loja para dados (F2) um `index()` pegou a ocorrência errada e deixou `buy_item` duplicado em `shop_manager.gd`. Corrigido (arquivo reconstruído e revisado).
- Novo `tools/lint_gd.py` (funções/variáveis duplicadas, parênteses, indentação, blocos vazios) para pegar esse tipo de falha antes da Godot; todos os `.gd` passam. Rode `python3 tools/lint_gd.py` junto com `validate_scenes.py`.

### F8 (parte 2) — Coração de Nymara: IMPLEMENTADA (não executada na Godot)
**Fluxo novo da campanha:** Guardião → Santuário do Último Jardim → **Coração de Nymara (final)**. Vencer o Jardineiro agora mostra a tela de fase concluída ("Descer ao Coração de Nymara") em vez de encerrar a campanha; a vitória final (epílogo + "PARABÉNS" + créditos) vem depois do Coração. Saves antigos com a campanha já concluída também liberam o Coração.
**Feito**
- Fase `heart_run.tscn` + `heart_map.tscn` (mapa gerado: Câmara de Acesso com estação, terminal e nave; 2 ecos de Nymara com registros novos `reg_coracao_a/b` e 1 Núcleo descoberto; ~56 obstáculos; 9 caches; arena central; barreira já aberta via novo `RootGate.start_open`). Perfil de ondas `data/waves/03_coracao.tres`.
- Chefe `HeartBoss` (`scripts/enemies/heart_boss.gd`, 2600 de vida, recompensa 3–5 Núcleos via novos `EnemyData.nucleos_min/max`): **Etapa 1 Defesa** (raízes + invocações, vulnerável até 66%); **Etapa 2 Exposição** (núcleo protegido, 4 `estrutura_raiz` ao redor que lançam raízes telegrafadas; "Estruturas restantes: N"); **Etapa 3 Decisão** (núcleo exposto com raízes, invocações e anel de projéteis; a Rede só se rende quando a vida do Coração ACABA (golpe fatal): os inimigos somem e abre a escolha; corrigido em F8.1). Nunca morre antes da decisão (`die()` bloqueado, veneno/DoT respeitam as etapas).
- Escolha final (`DecisionScreen`): **Plantar a Última Semente (restaurar Nymara)** ou **Entregar a Semente à Rede Raiz (coexistir)**; o epílogo muda pela escolha e pelos registros lidos (≥ 8); `last_ending` salvo. HUD mostra objetivo por etapa e "Fase N" na barra do chefe.
- Arte nova (`coracao.png`, `estrutura.png`), `EnemyData` novos (`11_coracao_rede`, `12_estrutura_raiz`), comportamento `estrutura` no `enemy.gd`, botão "Coração de Nymara" no menu (aparece ao liberar), `tools/smoke_heart.gd` (3 etapas + decisão + fim).
**Não testado na Godot:** toda a fase. Prováveis ajustes: dificuldade (vida 2600, ondas, volumes de raízes), posição/escala do sprite do Coração (128 px), estruturas posicionadas por `is_free_spot`, legibilidade da tela de decisão, tempo do smoke (`smoke_heart.gd` espera até 4000 quadros).
**Ainda falta do GDD:** sinergia "Micélio + Adaptabilidade" (sem mutação equivalente), remapeamento de botões do gamepad, "Revisitar o mundo" (pós-jogo, fora do MVP).
**Próximo:** testar tudo (`docs/QA_CHECKLIST.md`), balancear com os números reais e fechar F9 (exportação Web e medições).

### F8 (parte 1) — Nuvem de Esporos, Dardo, sinergia e gamepad: IMPLEMENTADA (não executada na Godot)
**Feito**
- **Nuvem de Esporos** (tecla **F**, gamepad **Y**): mutação temporária "Nuvem de Esporos" (Ressonância, 3 níveis, +25% de área por nível). Nuvem de 6 s que **retarda (−35%) e enfraquece (+25% de dano recebido)** os inimigos dentro; recarga 14 s (afetada por `skill_cd_mult`); até 4 ativas. Evolução **Nuvem em Cadeia** (precisa da Nuvem + Ressonância Profunda + 3 melhorias de Ressonância): inimigo enfraquecido que morre cria uma nuvem menor (40% de chance). Números em `data/abilities/01_nuvem_esporos.tres`. HUD mostra o botão só depois de escolher a mutação.
- **Dardo de Fotossíntese**: mutação temporária (Predação, 3 níveis, +25% de dano por nível) que liga uma segunda arma automática rápida (0,38 s, alcance 420). Marca o alvo (losango amarelo, 4 s); dardos seguintes causam +60% nele. Dados em `data/weapons/dardo_fotossintese.tres` (`WeaponData` ganhou `bonus_marcado`, `duracao_marca`, `escala_por_nivel`).
- **Sinergia Pulso de Raízes + Nuvem de Esporos** (GDD 6.3): com a Nuvem, o Pulso deixa os atingidos vulneráveis por 5 s. A sinergia Ruptura + Casca Regenerativa já existia; Espinho + Cadência/Núcleo Perfurante funcionam pelos atributos.
- **Gamepad**: Input Map com analógico esquerdo/D-pad (mover), A pulso, RB ruptura, X emergência, Y nuvem, B interagir (segurar para extrair), Back mapa, Start pausa; mira segue a direção do movimento quando o último dispositivo é o gamepad (volta ao mouse ao mexer o mouse); botões das telas ganham foco por D-pad quando há controle conectado (cartas de mutação já focam a primeira). O remapeamento de teclas preserva os eventos de gamepad.
- `StatRules` +2 atributos (`cloud_power`, `dart_level`); `UpgradeData.requer_upgrade`; `smoke_test.gd` usa a Nuvem e confere os dados novos.
**Não testado na Godot:** tudo acima; sobretudo o foco por gamepad nos menus, o equilíbrio (Nuvem +25% de dano em chefes, Dardo) e a sobreposição de 5 caixas de habilidade no HUD.
**Ainda falta do F8:** Coração de Nymara (chefe final em 3 etapas + escolha do final), a sinergia "Micélio + Adaptabilidade" (não há mutação "Adaptabilidade" no jogo), remapeamento de botões do gamepad na tela de configurações.
**Próximo passo sugerido:** F8 parte 2 — Coração de Nymara (nova fase/arena, chefe de 3 etapas, decisão final e epílogo) — ou F9 (QA/Web/README) se preferir fechar a versão atual antes.

### F7 — Áudio e integração: IMPLEMENTADA (não executada na Godot)
**Feito**
- Novos recursos `SfxEntry`/`SfxBank` e `MusicSet`; `data/audio/sfx_bank.tres` (25 sons: stream, volume, tom e intervalo mínimo por som) e `data/audio/music_set.tres` (trilhas, volumes, queda da trilha calma, abafar na pausa, entrada gradual, velocidade do crossfade). Gerados por `tools/build_audio_bank.py`.
- `AudioManager` enxuto (de ~250 para ~150 linhas): sem geração procedural, lê o banco/música; pool de 12 players; crossfade explorar↔combate; entrada gradual; música abaixa 9 dB na pausa; silencia o Master quando a janela/aba perde o foco e restaura ao voltar; trilhas recomeçam sozinhas se o loop falhar. API igual (`play_sfx`, `start_music`, `stop_music`, `set_combat_intensity`, `apply_volumes`, nova `has_sfx`).
- Músicas com marcador de loop dentro do WAV (chunk `smpl`, "Detect From WAV" da Godot); `default_bus_layout.tres` com Music e SFX.
- Sons que estavam só no banco agora tocam: `gate_open` (barreira abre), `mechanism` (mecanismo ativado), `shield` (Escudo de Campo recarrega), `heal` (Dose de Biomassa). `step` está no banco mas não é usado (evitei repetição chata).
- `smoke_test.gd`: confere o banco de sons.
**Não testado na Godot:** importação dos WAV (loop pelo `smpl`), crossfade, silêncio ao perder o foco no navegador, desbloqueio de áudio no Web (precisa de clique/tecla antes do primeiro som).
**Limitações:** entidades ainda não têm `AudioStreamPlayer2D` próprios (sons são globais, sem posição); sem remapeamento de volumes por categoria além de Música/SFX.
**Próxima fase:** F8 — conteúdo pendente do GDD (Coração de Nymara com 3 etapas e decisão, Nuvem de Esporos, Dardo de Fotossíntese, sinergias, gamepad). É a maior; posso começar por Nuvem de Esporos + gamepad + sinergias e deixar o chefe final para o passo seguinte.

### F2 — Recursos de dados: IMPLEMENTADA (não executada na Godot)
**Feito** (os valores foram extraídos do código real: o comportamento padrão não muda)
- Novas classes `Resource`: `WaveProfile` + `WaveStage`, `ThreatEventData`, `EliteModifier`, `BuffData`, `StatRules`; `ShopItemData` ganhou o efeito do item (`tipo`, `valor`, `valor_max`, `buff_id`, `mods_add/mul`, `sempre_oferecido`).
- Novos `.tres`: `data/waves/` (floresta e jardim: 6 etapas com pesos, lote, máx. de elites, tetos, intervalos, escala de vida, distâncias, pressão com chefe, elites), `data/events/` (2 enxames + crise), `data/elites/` (4 modificadores), `data/buffs/` (6, com nome no HUD e duração), `data/rules/stat_rules.tres` (base de vida/velocidade/O2, 29 atributos-base e 29 limites). Os 9 itens da loja têm o efeito em dados (a Mira passou a ser `mods_mul` do item).
- Constantes removidas do código: `SpawnDirector` (CAP, RAMP, HARD_CAP, MIN/MAX_DIST, pesos, etapas, elites), `WorldEvents` (horários, durações, recompensas), `RunState` (`BASE_*`, `STAT_LIMITS`, `BUFF_DEFS`), `Enemy.setup` (modificadores de elite) e explosão da Anomalia em `Run`, nomes de buffs do HUD, durações de buffs na loja/jogador, `match` de itens em `ShopManager` (agora por `tipo`).
- Escolha do perfil por fase: `SpawnDirector.profile_id` ("floresta" por padrão; `garden_run.tscn` usa "jardim"). `stage_name` virou `director.stage_name_at(t)`.
- `smoke_test.gd`: 5 checagens novas; `validate_scenes.py` agora entende `sub_resource` em `.tres` e exige `stat_rules.tres`/perfil.
**Não feito de propósito:** `SfxBank` entra na F7 (áudio); `PlayerStats` foi fundido no `StatRules`; vida/dano/limites dos chefes continuam nos `.tres` dos inimigos e `gardener.gd` (constantes de ciclo do Jardineiro ainda no script).
**Não testado na Godot:** carregamento dos `.tres` com sub-recursos, arrays/dicionários no Inspector, o `sort_custom` dos eventos, equivalência numérica (deve ser idêntica).
**Para testar:** abrir `data/waves/01_floresta.tres` e `data/rules/stat_rules.tres` no Inspector; rodar os smoke tests; jogar e conferir etapas no HUD, eventos aos 9/14/17 min e a loja (todos os 9 itens).
**Próxima fase:** F7 — áudio: `SfxBank`/`MusicSet`, `AudioManager` enxuto com crossfade, loop dos .wav, foco da janela.

### Ajustes pós-teste do usuário (F6.1)
- HUD: o ícone de Emergência cobria o "R"; agora o texto das 4 habilidades é alinhado à direita, o ícone fica centralizado à esquerda e as caixas ficaram mais largas (148/156 px).
- Dificuldade do Santuário do Último Jardim (inimigos continuam durante o chefe): Jardineiro com 1300 de vida (era 1500), tiros 10 e raízes 20 de dano (eram 12/24), janelas de exposição maiores (7 s e 5,5 s), blindagem 6 s, tiros menos frequentes, leque da fase 2 com 4 tiros, 4/6 raízes, invocação a cada 20 s; ondas dos mecanismos com 2 criaturas (eram 3). Em qualquer chefe, o limite de inimigos comuns caiu de 50% para 40% e o intervalo de surgimento ficou 30% maior.
- Projéteis (do jogador e dos inimigos) agora param nas muralhas e na barreira fechada (`WorldMap.is_inside_wall`), com uma faísca; árvores/cristais/pilares continuam não bloqueando tiros.
- Menu principal: botões menores (250×38), alinhados à esquerda, que crescem 18% ao serem selecionados (mouse por cima ou teclado: setas/Tab, Enter); "Nova Expedição" já começa selecionado.
**Não testado na Godot.** Se ainda estiver difícil, os números estão em `gardener.gd` (constantes no topo), `10_jardineiro_vazio.tres` e `garden_objectives.gd` (Inspector).

### F6 — Interface com a arte nova: IMPLEMENTADA (não executada na Godot)
**Feito**
- `ui/game_theme.tres`: painéis (modal, carta, carta de evolução, carta adquirida, detalhe, HUD, chefe, habilidade), botões (4 estados) e barras (fundo + HP/O2/XP/chefe) agora são `StyleBoxTexture` dos PNGs de `assets/art/ui/` (9-patch, margem 8; barras margem 0/2). O foco do botão continua o contorno dourado (StyleBoxFlat). Todas as telas herdam o novo visual sem mudar de cena.
- `hud.tscn`: vinhetas de oxigênio e de dano viram PNGs; ícones (arma, pulso, ruptura, emergência) ao lado do texto das habilidades (caixas mais largas: 132/140 px).
- Menu principal: fundo em 3 camadas (`BgFar/BgMid/BgNear`, atrás do desenho de esporos animados) e logo em PNG; `draw_backdrop = false` (o desenho procedural continua como reserva).

**Não testado (precisa da Godot):** legibilidade do texto sobre os painéis texturizados, cantos 9-patch, posição dos ícones no HUD (podem encostar no texto), logo (a fonte do logo depende do TTF do sistema que gerou), nitidez em escala.
**Limitações:** mapa (M), loja, laboratório, codex e tela de vitória usam o tema novo mas não ganharam ícones próprios; fonte do jogo segue a padrão da Godot; sem transições de tela.
**Próxima fase (ordem do prompt):** F2 — conteúdo/dificuldade (balanceamento em Resources, eventos); depois F7 (áudio na Godot: loops, barramentos, importação), F8, F9.

---

## Histórico anterior

> Revisão estática (a Godot não pôde ser executada no ambiente de edição). Só o `validate_scenes.py` rodou (45 cenas, 0 problemas).
> Após aplicar os lotes, rode: `godot --headless --path . --import` (importa o novo terreno) e depois
> `godot --headless --path . -s res://tools/smoke_test.gd` e `... -s res://tools/smoke_garden.gd`.

## Feito
- Base: loop completo, mapa em cena, oxigênio, 6 inimigos + elite + ninhos + Guardião, loja, 15 melhorias + 3 evoluções, 15 mutações permanentes, save validado.
- Lote 1 (robustez): backup de save só se íntegro, gravação agrupada de configurações, bestiário salvo na hora, elite sem retry por quadro, evento interrompido quando o chefe desperta.
- Lote 2 (GDD 5.2): remapeamento de teclas (Configurações > Controles) e textos de controle dinâmicos.
- Lote 3 (GDD 14.1): **Santuário do Último Jardim**.
  - Fluxo: Guardião derrotado → tela "Guardião derrotado" (`LevelCompleteScreen`) → entrar no Jardim ou menu. O menu ganha o botão "Santuário do Último Jardim" (`garden_unlocked` no save). "Nova expedição" na morte reinicia o mesmo nível.
  - Missão dedicada com estado novo (só mutações permanentes), 2 terminais de loja, 2 bolsões de ar, 2 zonas contaminadas, 3 registros (um com Núcleo), 14 caches, 112 obstáculos.
  - `GardenObjectives`: 3 mecanismos (30 s cada, ondas crescentes, só avança perto do mecanismo); ao concluir abre a passagem.
  - `Gardener` (Jardineiro Vazio): blindado por padrão, janelas de vulnerabilidade (5,5 s / 4 s na fase 2), leque de disparos, raízes telegrafadas em linha, invocações na fase 2; veneno também respeita a blindagem.
  - `Run` parametrizado (`level_id`, `boss_id`, `starting_record`, `intro_text`, `objective_text()`); `SpawnDirector` com `time_offset`/`first_elite_time`; `WorldEvents.enabled`.
  - Epílogo/vitória agora ocorrem após o Jardineiro Vazio (provisório: `campaign_completed`).
  - Testes: `tools/smoke_garden.gd` (novo) e ajustes em `smoke_test.gd`.

## Em andamento
- Nada pela metade.

## Falta (GDD)
1. Coração de Nymara (3 etapas + decisão) e escolha de final; mover o `campaign_completed` para ele.
2. Nuvem de Esporos e Dardo de Fotossíntese; sinergias extras.
3. Gamepad; localização.
4. Arte/áudio reais (hoje tudo é `_draw()` e áudio procedural); terreno do Jardim é gerado por script (substituível).
5. Balanceamento por teste real (vida do Jardineiro 1500, ondas, dificuldade inicial `time_offset = 600`).

## Próximo passo
Coração de Nymara: nível final com chefe em 3 etapas (defesa, exposição, decisão) reaproveitando `Run`/`GardenObjectives`/`Gardener`, e fechar a campanha lá.

## Problemas conhecidos / riscos
- Nada foi executado na Godot; testes automatizados novos não foram rodados.
- Eventos e ondas de mecanismo criam inimigos acima do teto normal (limite duro 70); medir FPS no navegador.
- Jardineiro e ondas sem playtest: valores são palpites iniciais.
- O arquivo `.import` do `garden_terrain.png` será criado pela Godot na primeira abertura.
- `smoke_test` não restaura o `.bak` do seu save.
- Em layouts não QWERTY o nome de tecla exibido pode divergir.
