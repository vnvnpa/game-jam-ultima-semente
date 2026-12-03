# Atualização GDD 2.0 (base: commit V:0.4)

## ANTES DE TUDO
1. **Apague a pasta `ultima_semente/ultima_semente/`** (aninhada, é o meu zip anterior, errado). O zip anterior não deve ser usado.
2. Se o erro `Function "play_event()" not found` ainda aparecer, rode `git checkout -- .` (ou restaure o commit V:0.4) antes de aplicar este zip. Ele foi feito em cima dos arquivos reais e preserva `play_event`, sprites, `Quality`, etc.
3. Extraia este zip na raiz do repositório (a pasta que contém `ultima_semente/`), mesclando.
4. Abra no Godot (importa o novo `minhoca.png`) e rode:
   `godot --headless --path . -s res://tools/smoke_test.gd` e `-s res://tools/smoke_broto.gd`
   **Nada disso foi executado na Godot** (não tenho a engine aqui): só os validadores do projeto (`run_checks.py`), que mantêm os 2 avisos de sempre.

## O que mudou
Ver o topo de `PROGRESSO.md`. Arquivos: `enemy.gd`, `boss.gd`, `gardener.gd`, `heart_boss.gd`, `player.gd`, `projectile.gd`, `spawn_director.gd`, `run.gd`, `fun_mode.gd`, `world_layout.gd`, `game_over_screen.gd`, `enemy_data.gd`, `wave_profile.gd`, 6 `.tres` de inimigos alterados + `14_minhoca_kaizen.tres`, perfis de onda (03, 04, 05 + novo 06), `fun_gears_run.tscn`, `build_fun_modes.py`, manifest + sprite da Minhoca, `smoke_broto.gd`. `mudancas.diff` mostra tudo (exceto binários).

## Contradições / lacunas no GDD 2.0 (o que decidi)
1. **Anomalia**: dano 15 (catálogo) vs 10 (11.4). Usei 15.
2. **Parasita**: 11.1 (cura 1/s, +8% dano, aliados atravessam bolsão) vs 11.2 (+30% velocidade, +25% dano). Usei 11.1.
3. **Parasita na Floresta**: 11.1 diz que não aparece, mas a tabela de ondas da Floresta o inclui a partir de 1020 s. Mantive a tabela.
4. **Bolsão**: 10.2/11.2 dizem que o Broto é o "único" que atravessa, mas Minhoca e aliados fortalecidos também atravessam. Reescreva o texto.
5. **Prisão do Broto / respiro**: 11.3 diz prisão 0,8 s, imunidade 0,8 s e espera 0,5 s; a seção 20 fala em imunidade de 1,5 s; **os dados reais têm `latch_grace` 1,5 e `intervalo_ataque` 2,5**. NÃO mexi (mais fácil que o texto novo). Se quiser o texto: `Player.latch_grace = 0.8` (Inspector) e `13_broto_voraz.tres intervalo_ataque = 0.5`.
6. **Dano do Broto**: 2,5/s (catálogo) vs "3" (parágrafo Agarrar). Mantive 2,5.
7. **Numeração**: "11.3,5" e "(ver 10.2)" no catálogo apontam para seções erradas.
8. **Minhoca, regras sobrepostas** (gruda 4 s / "ataque prisional mais raro" / 1ª vítima dura o dobro): implementei 1ª vítima = prisão 8 s; depois 30% prisão 4 s, 70% investida.
9. **Minhoca, recompensa**: XP 12 e Biomassa 15–30, mas o Broto "não dá farm". Cada Broto que germina vira fonte de Biomassa. Mantive o GDD (exceto Minhoca de Broto invocado por chefe, sem recompensa). **Decida.**
10. **Limite de Minhocas**: o GDD não diz. Coloquei 4 simultâneas (`Enemy.KAIZEN_MAX`). Sem isso, bandos de 5–8 Brotos viram dezenas.
11. **Guardião, fase 2**: texto "o dobro de Brotos", números 8 → 12.
12. **Estrutura de Raiz**: "espera 8 s" (catálogo) vs "a cada 4,5 s" (11.2/12.3). Interpretei: 4,5 s = raízes; 8 s = espera entre projéteis de reação (dano 5 = campo Dano do catálogo).
13. **Coração, "círculo"**: o GDD não dá raio. Usei 460 px (`HeartBoss.leash_radius`) porque as Estruturas ficam a 300 px (o círculo da arena, 260, as deixaria de fora).
14. **Parasitas no bolsão** (10.2): frase confusa e sem números. Implementei 5 a cada 10 s, máx. 10 vivos, fora da bolha, sem recompensa. **Modo Chefes não tem ondas**: ficou sem Parasitas.
15. **Infinito/Horda, "chefe por nível"**: pode acontecer a cada nível; limitei a 1 por vez e fila de 1. Sem isso, seriam dezenas de chefes. Recompensa +40 Biomassa (suposição).
16. **Engrenagens** compartilhava o perfil do Jardim (história). Criei `06_engrenagens.tres` para ligar os Parasitas sem afetar a fase 2.
17. **Elites**: "1ª elite aos 150 s" (14.2) vs "a cada 210 s" (tabela do Jardim).
18. **Esporídeo**: dano de contato 18, mas ele fica a 140 px: o dano quase nunca ocorre.
19. Pilar 4 ("dano e velocidade não escalam") vs Minhoca absorvendo atributos e Parasita +8% de dano.

## Não feito / a validar
- Sangramento do Kael não tem efeito visual (só o texto de derrota). Mordida da Minhoca usa a animação `latch`; sem sons próprios.
- Estrutura/Coração/chefes por nível: testes escritos mas não rodados.
- O GDD no repositório (`docs/GDD_Projeto_Ultima_Semente.md`) continua na v1.2; coloque a 2.0 lá.
