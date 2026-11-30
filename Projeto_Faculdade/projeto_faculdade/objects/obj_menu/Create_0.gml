/// @description Create de obj_menu — configura a interface e inicializa a seleção.
// A aparência fica separada dos comandos. Use -1 para manter o desenho provisório.
tema_menu = {
    largura: 640, altura: 360,
    botoes_y: 126, botao_largura: 320, botao_altura: 44, intervalo: 9,
    titulo_y: 48, subtitulo_y: 88, logo_largura: 400, logo_altura: 48,
    indicador_largura: 20, indicador_folga: 8,
    fonte: fnt_matematica, escala_titulo: 1.95, escala_texto: 1,
    fundo: UI_NOITE,
    cores_botao: [
        UI_ARDOISIA,
        UI_MADEIRA,
        make_color_rgb(65, 43, 34),
        UI_NOITE
    ],
    borda: UI_OURO,
    texto: UI_MARFIM, texto_desabilitado: make_color_rgb(155, 156, 166),
    sprite_fundo: -1, sprite_logo: -1, sprite_indicador: -1, sprite_decoracao: -1,
    escala_fundo: 1, escala_logo: 1, escala_indicador: 1, escala_decoracao: 1,
    escala_botao: 1, mostrar_rotulos: true,
    // Cada entrada é { sprite: recurso, quadro: subimagem }, ou -1 para usar a cor.
    // Ordem: normal, selecionado, pressionado, desabilitado.
    imagens_botao: [-1, -1, -1, -1]
};

display_set_gui_size(tema_menu.largura, tema_menu.altura);

opcoes_principais = [
    { rotulo: "Novo Jogo", acao: "novo", habilitada: true },
    { rotulo: "Continuar", acao: "continuar", habilitada: false },
    { rotulo: "Configurações", acao: "configuracoes", habilitada: true },
    { rotulo: "Sair", acao: "sair", habilitada: true }
];

opcoes_configuracoes = [
    { rotulo: "Modo de exibição", acao: "exibicao", habilitada: true },
    { rotulo: "Som do jogo", acao: "som", habilitada: true },
    { rotulo: "Voltar", acao: "voltar", habilitada: true }
];

// As duas páginas usam os mesmos limites para desenhar e detectar cliques.
var _paginas = [opcoes_principais, opcoes_configuracoes];
var _x = (tema_menu.largura - tema_menu.botao_largura) / 2;
for (var p = 0; p < array_length(_paginas); p++) {
    var _opcoes = _paginas[p];
    for (var i = 0; i < array_length(_opcoes); i++) {
        var _opcao = _opcoes[i];
        _opcao.x = _x;
        _opcao.y = tema_menu.botoes_y + i * (tema_menu.botao_altura + tema_menu.intervalo);
    }
}

/// Troca a lista ativa sem carregar outra sala nem reaproveitar um clique anterior.
/// @param {Bool} _configuracoes Indica se o submenu deve ficar visível.
/// @param {Real} _selecao Índice inicial na lista de destino.
abrir_pagina_menu = function(_configuracoes, _selecao) {
    menu_em_configuracoes = _configuracoes;
    opcoes_menu = _configuracoes ? opcoes_configuracoes : opcoes_principais;
    menu_selecionado = _selecao;
    menu_pressionado = -1;
};
abrir_pagina_menu(false, 0);

// O INI é separado do progresso da partida. Sem arquivo, valem janela e som ligado.
// A janela é externa à GUI de 640 × 360. A margem reserva espaço para a moldura e a barra de tarefas.
janela_menu = {
    escala_alvo: 2,
    margem_horizontal: 32,
    margem_vertical: 96,
    espera_windows: 10,
    passos: 1,
    centralizar: false
};

arquivo_configuracoes = "configuracoes.ini";
if (!variable_global_exists("config_jogo")) {
    global.config_jogo = {
        tela_cheia: false,
        som_ligado: true,
        volume_ativo: audio_get_master_gain(0)
    };

    if (file_exists(arquivo_configuracoes)) {
        ini_open(arquivo_configuracoes);
        global.config_jogo.tela_cheia = ini_read_string("video", "modo", "janela") == "tela_cheia";
        global.config_jogo.som_ligado = ini_read_string("audio", "som", "ligado") != "desligado";
        global.config_jogo.volume_ativo = max(0, ini_read_real("audio", "volume_ativo", global.config_jogo.volume_ativo));
        ini_close();
    }

    if (window_get_fullscreen() != global.config_jogo.tela_cheia) {
        window_set_fullscreen(global.config_jogo.tela_cheia);
        janela_menu.passos = janela_menu.espera_windows;
    }
    audio_set_master_gain(0, global.config_jogo.som_ligado ? global.config_jogo.volume_ativo : 0);
}

/// Persiste as preferências apenas quando o jogador muda uma opção.
salvar_configuracoes_menu = function() {
    var _config = global.config_jogo;
    ini_open(arquivo_configuracoes);
    ini_write_string("video", "modo", _config.tela_cheia ? "tela_cheia" : "janela");
    ini_write_string("audio", "som", _config.som_ligado ? "ligado" : "desligado");
    ini_write_real("audio", "volume_ativo", _config.volume_ativo);
    ini_close();
};

mouse_menu_x = device_mouse_x_to_gui(0);
mouse_menu_y = device_mouse_y_to_gui(0);

/// Desenha um sprite centralizado na área, mantendo a proporção e compensando a origem.
/// @param {Asset.GMSprite} _sprite Recurso a desenhar.
/// @param {Real} _quadro Subimagem a desenhar.
/// @param {Real} _x Coordenada esquerda da área.
/// @param {Real} _y Coordenada superior da área.
/// @param {Real} _w Largura da área.
/// @param {Real} _h Altura da área.
/// @param {Real} _escala Fração do tamanho máximo disponível.
desenhar_sprite_menu = function(_sprite, _quadro, _x, _y, _w, _h, _escala) {
    var _sw = sprite_get_width(_sprite);
    var _sh = sprite_get_height(_sprite);
    var _s = min(_w / _sw, _h / _sh) * clamp(_escala, 0, 1);
    var _sx = _x + (_w - _sw * _s) / 2 + sprite_get_xoffset(_sprite) * _s;
    var _sy = _y + (_h - _sh * _s) / 2 + sprite_get_yoffset(_sprite) * _s;
    draw_sprite_ext(_sprite, _quadro, _sx, _sy, _s, _s, 0, c_white, 1);
};
