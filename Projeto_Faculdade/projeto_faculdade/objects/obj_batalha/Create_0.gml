/// @description Create de obj_batalha — prepara a máquina de estados, as questões e os combatentes.
// A sala rm_battle instancia este controlador uma vez por encontro.
/// ==========================================
/// CONFIGURAÇÕES GERAIS
/// ==========================================

// Resolução da interface
display_set_gui_size(640, 360);

// Vida dos personagens
jogador_hp_max = 100;
jogador_hp = jogador_hp_max;

inimigo_hp_max = 100;
inimigo_hp = inimigo_hp_max;

// Dano das habilidades
// A posição no array de dano corresponde à posição da habilidade no menu.
dano_habilidades = [10, 15, 20, 25];

// Dano do inimigo
dano_inimigo = 10;

// Nome do inimigo
if (variable_global_exists("battle_enemy_name")) {
    nome_inimigo = global.battle_enemy_name;
} else {
    nome_inimigo = "Slime";
}

// Importa vida do inimigo, se disponível
if (variable_global_exists("battle_enemy_hp")) {

    inimigo_hp = global.battle_enemy_hp;
    inimigo_hp_max = global.battle_enemy_max_hp;
}

// Progresso da batalha
turno = 1;

// Controle de questões
// O array guarda IDs, que continuam válidos mesmo quando a ordem do cadastro muda.
questoes_usadas = [];


/// ==========================================
/// CARREGAMENTO DO BANCO
/// ==========================================

scr_carregar_banco_questoes();


/// ==========================================
/// HABILIDADES
/// ==========================================

// Cada struct separa o nome exibido do tema usado no sorteio.
habilidades = [
    {
        nome: "Bola de Fogo",
        tema: "funcoes"
    },
    {
        nome: "Onda Arcana",
        tema: "limites"
    },
    {
        nome: "Corte Derivativo",
        tema: "derivadas"
    },
    {
        nome: "Explosão Integral",
        tema: "integrais"
    }
];


// Habilidade selecionada
habilidade_selecionada = 0;

// Questão atual
questao_atual = undefined;

// Alternativas embaralhadas
// A posição correta é a da lista embaralhada, e não a posição cadastrada no banco.
alternativas_atual = [];
resposta_correta = -1;

// Controle de resposta
resposta_jogador = -1;
resposta_certa = false;

// Resolução
// As linhas medidas ficam em memória para o Draw GUI reutilizá-las em cada quadro.
linhas_resolucao = [];
pagina_resolucao = 0;
altura_linha_resolucao = 0;
linhas_por_pagina = 0;
texto_resultado = "";
proximo_estado = "";


// Temporizadores
// Os tempos são expressos em segundos e reiniciados nas transições de estado.
tempo_estado = 0;
duracao_animacao = 0.6;


// Controle de menu
menu_selecionado = 0;

// Estado inicial
estado = "ESCOLHER_HABILIDADE";


// A arena ocupa o topo da GUI de 640 × 360. Cada combatente tem centro e tamanho próprios.
visual_batalha = {
    painel_y: 152,
    jogador: { x: 165, y: 106, tamanho: 64, barra_x: 50, barra_y: 40 },
    inimigo: { x: 470, y: 54, tamanho: 64, barra_x: 365, barra_y: 126 },
    habilidade_x: 20, habilidade_y: 216, habilidade_w: 290, habilidade_h: 42,
    habilidade_passo_x: 310, habilidade_passo_y: 49,
    alternativa_y: 241, alternativa_passo: 42, alternativa_h: 38,
    resolucao_y: 198, continuar_y: 316, continuar_h: 26
};
// Os objetos já apontam para os sprites exclusivos de batalha.
personagem_jogador = instance_create_layer(visual_batalha.jogador.x, visual_batalha.jogador.y, "Instances", obj_jogador);
personagem_inimigo = instance_create_layer(visual_batalha.inimigo.x, visual_batalha.inimigo.y, "Instances", obj_inimigo);

// Preserva a proporção e centraliza a imagem mesmo se o próximo sprite tiver outra origem.
var _retratos = [personagem_jogador, personagem_inimigo];
visual_batalha.posicoes = [visual_batalha.jogador, visual_batalha.inimigo];
var _posicoes = visual_batalha.posicoes;
for (var i = 0; i < array_length(_retratos); i++) {
    var _personagem = _retratos[i];
    var _sprite = _personagem.sprite_index;
    var _largura = sprite_get_width(_sprite);
    var _altura = sprite_get_height(_sprite);
    var _escala = _posicoes[i].tamanho / max(_largura, _altura);
    _personagem.image_xscale = _escala;
    _personagem.image_yscale = _escala;
    _personagem.x += (sprite_get_xoffset(_sprite) - _largura / 2) * _escala;
    _personagem.y += (sprite_get_yoffset(_sprite) - _altura / 2) * _escala;
}
