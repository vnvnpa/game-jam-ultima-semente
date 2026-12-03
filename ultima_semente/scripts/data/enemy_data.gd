class_name EnemyData
extends Resource
## Dados configuráveis de um inimigo (GDD 16.5). Editáveis no Inspector.

@export var id: String = ""
@export var nome: String = "Larva-Fértil"
@export_multiline var descricao: String = ""
## perseguidor, veloz, distancia, tanque, esporideo, parasita, ninho, estrutura, broto, minhoca, chefe
@export var comportamento: String = "perseguidor"
@export var vida_maxima: float = 30.0
@export var dano: float = 5.0
@export var velocidade: float = 70.0
@export var experiencia: int = 2
@export var biomassa_minima: int = 1
@export var biomassa_maxima: int = 3
@export var raio: float = 10.0
@export var cor: Color = Color(0.8, 0.3, 0.6)
@export var cor_detalhe: Color = Color(1.0, 0.8, 0.9)
## Intervalo entre ataques de contato ou disparos, em segundos.
@export var intervalo_ataque: float = 0.8
## Distância preferida do alvo (inimigos de longa distância).
@export var alcance_preferido: float = 0.0
## Parâmetros livres por comportamento (ex.: multiplicador de investida).
@export var parametro_a: float = 0.0
@export var parametro_b: float = 0.0
## broto: a = prisão (s), b = distância em que nota o jogador (px), c = chance (0 a 1) de se enterrar e virar Minhoca Kaizen.
## minhoca: a = duração da prisão (s), b = duração do sangramento (s), c = dano/s do sangramento.
@export var parametro_c: float = 0.0
## Só quem tem isto atravessa os bolsões de ar (ex.: Broto Voraz). Os demais são barrados pela bolha.
@export var entra_em_bolsao: bool = false
## Bando: quantos surgem de uma vez nas ondas (1 = individual).
@export var grupo_min: int = 1
@export var grupo_max: int = 1
## Máximo vivo ao mesmo tempo, somando todos os bandos (0 = sem limite).
@export var max_vivos: int = 0
## Teto do multiplicador de vida que as ondas aplicam (0 = sem teto). Mantém o inimigo frágil até no Infinito.
@export var limite_escala_vida: float = 0.0
## Cena instanciada para este inimigo (editável: troque por uma cena própria).
@export var cena: PackedScene

## Folha de animação do sprite (assets/art/frames/*.tres). Vazio = desenho de reserva.
@export var frames: SpriteFrames
## Núcleos Primordiais dados ao derrotar este chefe (sorteio entre min e max, uma única vez).
@export var nucleos_min: int = 1
@export var nucleos_max: int = 2
