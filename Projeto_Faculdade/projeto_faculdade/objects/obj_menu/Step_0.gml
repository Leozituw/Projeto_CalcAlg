/// @description Step de obj_menu — resolve a seleção e executa no máximo uma ação por quadro.
// Redimensionar e centralizar em passos distintos evita disputar a transição do Windows.
if (janela_menu.passos > 0) {
    janela_menu.passos--;
    if (janela_menu.passos == 0 && !window_get_fullscreen()) {
        if (janela_menu.centralizar) {
            window_center();
        } else {
            // Usa múltiplos de 16 × 9 para manter a proporção também no tamanho reduzido.
            var _w = min(tema_menu.largura * janela_menu.escala_alvo,
                display_get_width() - janela_menu.margem_horizontal);
            var _h = min(tema_menu.altura * janela_menu.escala_alvo,
                display_get_height() - janela_menu.margem_vertical);
            var _unidades = max(1, floor(min(_w / 16, _h / 9)));
            window_set_size(16 * _unidades, 9 * _unidades);
            janela_menu.centralizar = true;
            janela_menu.passos = janela_menu.espera_windows;
        }
    }
}

if (menu_em_configuracoes && keyboard_check_pressed(vk_escape)) {
    abrir_pagina_menu(false, 2);
    exit;
}

var _total = array_length(opcoes_menu);
var _mx = device_mouse_x_to_gui(0);
var _my = device_mouse_y_to_gui(0);
var _sobre = -1;

for (var i = 0; i < _total; i++) {
    var _opcao = opcoes_menu[i];
    if (_opcao.habilitada &&
        _mx >= _opcao.x && _mx < _opcao.x + tema_menu.botao_largura &&
        _my >= _opcao.y && _my < _opcao.y + tema_menu.botao_altura) {
        _sobre = i;
        break;
    }
}

var _mouse_moveu = _mx != mouse_menu_x || _my != mouse_menu_y;
mouse_menu_x = _mx;
mouse_menu_y = _my;
if (_sobre >= 0 && _mouse_moveu) {
    menu_selecionado = _sobre;
}

var _direcao = keyboard_check_pressed(vk_down) - keyboard_check_pressed(vk_up);
var _confirmada = -1;

if (mouse_check_button_pressed(mb_left)) {
    // Captura a opção para que um clique iniciado fora dela não dispare uma ação.
    menu_pressionado = _sobre;
    if (_sobre >= 0) {
        menu_selecionado = _sobre;
    }
} else if (mouse_check_button_released(mb_left)) {
    if (menu_pressionado >= 0 && _sobre == menu_pressionado) {
        _confirmada = menu_pressionado;
    }
    menu_pressionado = -1;
} else if (_direcao != 0) {
    // A busca circular ignora as opções das etapas futuras.
    for (var j = 1; j <= _total; j++) {
        var _indice = (menu_selecionado + _direcao * j + _total) mod _total;
        if (opcoes_menu[_indice].habilitada) {
            menu_selecionado = _indice;
            break;
        }
    }
} else if (keyboard_check_pressed(vk_enter)) {
    _confirmada = menu_selecionado;
}

if (_confirmada < 0) {
    exit;
}
if (!opcoes_menu[_confirmada].habilitada) {
    exit;
}

switch (opcoes_menu[_confirmada].acao) {
    case "novo":
        // rm_game cria suas próprias instâncias. O inimigo prepara os dados de cada novo encontro.
        global.battle_active = false;
        room_goto(rm_game);
        break;

    case "configuracoes":
        abrir_pagina_menu(true, 0);
        break;

    case "exibicao":
        // A janela muda de modo sem alterar a área lógica da GUI ou a câmera.
        global.config_jogo.tela_cheia = !window_get_fullscreen();
        window_set_fullscreen(global.config_jogo.tela_cheia);
        janela_menu.centralizar = false;
        janela_menu.passos = global.config_jogo.tela_cheia ? 0 : janela_menu.espera_windows;
        salvar_configuracoes_menu();
        break;

    case "som":
        // Guarda o ganho efetivo antes de silenciar para restaurar o mesmo volume.
        var _config = global.config_jogo;
        if (_config.som_ligado) {
            _config.volume_ativo = audio_get_master_gain(0);
        }
        _config.som_ligado = !_config.som_ligado;
        audio_set_master_gain(0, _config.som_ligado ? _config.volume_ativo : 0);
        salvar_configuracoes_menu();
        break;

    case "voltar":
        abrir_pagina_menu(false, 2);
        break;

    case "sair":
        game_end();
        break;
}
