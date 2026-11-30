/// @description Draw GUI de obj_menu — apresenta o menu sem executar ações de navegação.
var _tema = tema_menu;
var _centro = _tema.largura / 2;

draw_set_alpha(1);
draw_set_color(_tema.fundo);
draw_rectangle(0, 0, _tema.largura, _tema.altura, false);
if (sprite_exists(_tema.sprite_fundo)) {
    desenhar_sprite_menu(_tema.sprite_fundo, 0, 0, 0, _tema.largura, _tema.altura, _tema.escala_fundo);
}
if (sprite_exists(_tema.sprite_decoracao)) {
    desenhar_sprite_menu(_tema.sprite_decoracao, 0, 0, 0, _tema.largura, _tema.altura, _tema.escala_decoracao);
}

// Filetes e pequenos losangos marcam o cabeçalho sem depender de texturas.
draw_set_color(UI_METAL);
draw_rectangle(16, 14, _tema.largura - 16, _tema.altura - 14, true);
draw_line(_centro - 112, 105, _centro + 112, 105);
draw_set_color(UI_OURO);
draw_triangle(_centro - 5, 105, _centro, 100, _centro + 5, 105, false);
draw_triangle(_centro - 5, 105, _centro, 110, _centro + 5, 105, false);

draw_set_font(_tema.fonte);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_set_color(UI_OURO);
if (!menu_em_configuracoes && sprite_exists(_tema.sprite_logo)) {
    desenhar_sprite_menu(_tema.sprite_logo, 0,
        _centro - _tema.logo_largura / 2, _tema.titulo_y - _tema.logo_altura / 2,
        _tema.logo_largura, _tema.logo_altura, _tema.escala_logo);
} else {
    var _titulo = menu_em_configuracoes ? "Configurações" : "RPG Matemático";
    draw_set_color(UI_NOITE);
    scr_ui_texto(_centro, _tema.titulo_y + 2, _titulo, _tema.escala_titulo);
    draw_set_color(UI_OURO);
    scr_ui_texto(_centro, _tema.titulo_y, _titulo, _tema.escala_titulo);
}
if (!menu_em_configuracoes) {
    draw_set_color(_tema.texto);
    scr_ui_texto(_centro, _tema.subtitulo_y, "Uma aventura pelo mundo do Cálculo",
        _tema.escala_texto);
}

for (var i = 0; i < array_length(opcoes_menu); i++) {
    var _opcao = opcoes_menu[i];
    var _w = _tema.botao_largura;
    var _h = _tema.botao_altura;
    var _estado_visual = 0;
    if (!_opcao.habilitada) {
        _estado_visual = 3;
    } else if (menu_pressionado == i) {
        _estado_visual = 2;
    } else if (menu_selecionado == i) {
        _estado_visual = 1;
    }

    var _imagem = _tema.imagens_botao[_estado_visual];
    var _tem_sprite = false;
    if (is_struct(_imagem)) {
        _tem_sprite = sprite_exists(_imagem.sprite);
    }
    if (_tem_sprite) {
        desenhar_sprite_menu(_imagem.sprite, _imagem.quadro,
            _opcao.x, _opcao.y, _w, _h, _tema.escala_botao);
    } else {
        var _borda = (_estado_visual == 1 || _estado_visual == 2) ? _tema.borda : UI_METAL;
        scr_ui_moldura(_opcao.x, _opcao.y, _opcao.x + _w, _opcao.y + _h,
            _borda, _tema.cores_botao[_estado_visual]);
    }

    if (_estado_visual == 1 || _estado_visual == 2) {
        if (sprite_exists(_tema.sprite_indicador)) {
            desenhar_sprite_menu(_tema.sprite_indicador, 0,
                _opcao.x - _tema.indicador_largura - _tema.indicador_folga,
                _opcao.y, _tema.indicador_largura, _h, _tema.escala_indicador);
        } else if (!_tem_sprite) {
            draw_set_color(_tema.borda);
            var _meio = _opcao.y + _h / 2;
            draw_triangle(_opcao.x - 12, _meio - 5, _opcao.x - 12, _meio + 5,
                _opcao.x - 5, _meio, false);
        }
    }

    // Os valores continuam legíveis mesmo que um sprite substitua o botão provisório.
    if (menu_em_configuracoes || _tema.mostrar_rotulos || !_tem_sprite) {
        var _rotulo = _opcao.rotulo;
        switch (_opcao.acao) {
            case "exibicao":
                _rotulo += window_get_fullscreen() ? ": Tela cheia" : ": Modo janela";
                break;
            case "som":
                _rotulo += global.config_jogo.som_ligado ? ": Ligado" : ": Desligado";
                break;
        }
        var _escala = min(_tema.escala_texto, (_w - 16) / max(1, scr_ui_largura_texto(_rotulo)));
        draw_set_color(_opcao.habilitada ? _tema.texto : _tema.texto_desabilitado);
        scr_ui_texto(_centro, _opcao.y + _h / 2, _rotulo, _escala);
    }
}

draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_font(-1);
draw_set_color(c_white);
