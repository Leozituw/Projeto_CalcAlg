// A textura de 24 pt usa o dobro das amostras, com o mesmo tamanho lógico na GUI.
#macro UI_FONTE_ESCALA 0.5

// Paleta visual. As cores não participam das regras de menu ou combate.
#macro UI_NOITE make_color_rgb(15, 19, 33)
#macro UI_ARDOISIA make_color_rgb(33, 42, 60)
#macro UI_MADEIRA make_color_rgb(85, 58, 40)
#macro UI_METAL make_color_rgb(120, 104, 82)
#macro UI_OURO make_color_rgb(224, 186, 114)
#macro UI_PERGAMINHO make_color_rgb(239, 220, 181)
#macro UI_MARFIM make_color_rgb(249, 235, 209)
#macro UI_TINTA make_color_rgb(48, 32, 26)

/// Desenha uma moldura simples com encaixes nos cantos.
function scr_ui_moldura(_x1, _y1, _x2, _y2, _borda, _fundo) {
    draw_set_color(_borda);
    draw_rectangle(_x1, _y1, _x2, _y2, false);
    draw_set_color(_fundo);
    draw_rectangle(_x1 + 2, _y1 + 2, _x2 - 2, _y2 - 2, false);
    draw_set_color(_borda);
    draw_rectangle(_x1 + 2, _y1 + 2, _x1 + 5, _y1 + 5, false);
    draw_rectangle(_x2 - 5, _y2 - 5, _x2 - 2, _y2 - 2, false);
}

/// Mede a largura do texto na GUI, usando a fonte ativa.
function scr_ui_largura_texto(_texto) {
    return string_width(_texto) * UI_FONTE_ESCALA;
}

/// Mede a altura do texto na GUI, usando a fonte ativa.
function scr_ui_altura_texto(_texto) {
    return string_height(_texto) * UI_FONTE_ESCALA;
}

/// Desenha texto com escala relativa ao tamanho lógico da fonte.
function scr_ui_texto(_x, _y, _texto, _escala = 1) {
    var _s = UI_FONTE_ESCALA * _escala;
    draw_text_transformed(_x, _y, _texto, _s, _s, 0);
}

/// Recebe largura e espaçamento nas mesmas unidades dos demais elementos da GUI.
function scr_ui_texto_quebrado(_x, _y, _texto, _sep, _largura) {
    var _s = UI_FONTE_ESCALA;
    draw_text_ext_transformed(_x, _y, _texto, _sep / _s, _largura / _s, _s, _s, 0);
}

/// Centraliza na vertical. Reduz apenas quando as linhas excedem o espaço da caixa.
function scr_ui_texto_caixa(_x, _y, _texto, _largura, _altura) {
    var _s = UI_FONTE_ESCALA;
    var _limite = _largura / _s;
    var _altura_texto = max(1, string_height_ext(_texto, -1, _limite));
    var _largura_texto = max(1, string_width_ext(_texto, -1, _limite));
    _s = min(_s, _altura / _altura_texto, _largura / _largura_texto);
    var _topo = _y + (_altura - _altura_texto * _s) / 2;
    draw_text_ext_transformed(_x, _topo, _texto, -1, _limite, _s, _s, 0);
}


/// @param {Real} _x Posição horizontal da barra na GUI.
/// @param {Real} _y Posição vertical da barra na GUI.
/// @param {Real} _largura Largura da barra na GUI.
/// @param {Real} _altura Altura da barra na GUI.
/// @param {Real} _hp Vida atual.
/// @param {Real} _hp_max Vida máxima, usada como referência de preenchimento.
/// @param {String} _nome Nome exibido acima da barra.
/// @function scr_ui_barra_hp
/// @description Desenha uma barra de vida.

function scr_ui_barra_hp(
    _x, _y, _largura, _altura,
    _hp, _hp_max, _nome
) {

    // Cartão de status e trilho da barra.
    scr_ui_moldura(_x - 8, _y - 28, _x + _largura + 8, _y + _altura + 7,
        UI_METAL, UI_ARDOISIA);
    draw_set_color(make_color_rgb(12, 20, 34));

    draw_rectangle(
        _x, _y,
        _x + _largura,
        _y + _altura,
        false
    );

    // Calcula preenchimento
    var _porcentagem = 0;

    if (_hp_max > 0) {
        _porcentagem = clamp(_hp / _hp_max, 0, 1);
    }

    // Barra de vida
    draw_set_color(make_color_rgb(88, 211, 165));

    if (_porcentagem <= 0.25) {
        draw_set_color(make_color_rgb(248, 133, 142));
    }
    else if (_porcentagem <= 0.5) {
        draw_set_color(UI_OURO);
    }

    draw_rectangle(
        _x + 2,
        _y + 2,
        _x + 2 + (_largura - 4) * _porcentagem,
        _y + _altura - 2,
        false
    );

    // Nome e HP
    draw_set_color(UI_MARFIM);

    scr_ui_texto(
        _x,
        _y - 20,
        _nome + "  " +
        string(_hp) + "/" + string(_hp_max)
    );
}


/// @param {Real} _x Posição horizontal na GUI.
/// @param {Real} _y Posição vertical na GUI.
/// @param {Real} _w Largura do botão.
/// @param {Real} _h Altura do botão.
/// @param {String} _texto Rótulo exibido.
/// @param {Bool} _selecionado Indica o destaque visual.
// Esta função só desenha. O Step de obj_batalha interpreta os cliques.
/// @function scr_ui_botao
/// @description Desenha um botão.

function scr_ui_botao(
    _x, _y, _w, _h,
    _texto, _selecionado
) {

    scr_ui_moldura(_x, _y, _x + _w, _y + _h,
        _selecionado ? UI_OURO : UI_METAL, _selecionado ? UI_MADEIRA : UI_ARDOISIA);

    draw_set_color(UI_MARFIM);

    scr_ui_texto_caixa(_x + 8, _y + 3, _texto, _w - 16, _h - 6);
}


/// Quebra texto pela largura real da fonte, preservando quebras explícitas.
/// @function scr_ui_quebrar_linhas
/// @param {String} _texto Conteúdo com quebras de linha opcionais.
/// @param {Real} _largura Largura máxima, em pixels da GUI, com a fonte ativa.
/// @returns {Array} Linhas prontas para desenhar, incluindo linhas em branco.
function scr_ui_quebrar_linhas(_texto, _largura) {
    var _linhas = [];
    var _inicio = 1;
    var _ultimo_espaco = 0;

    for (var i = 1; i <= string_length(_texto); i++) {
        var _caractere = string_char_at(_texto, i);

        if (_caractere == "\n") {
            _linhas[array_length(_linhas)] = string_copy(_texto, _inicio, i - _inicio);
            _inicio = i + 1;
            _ultimo_espaco = 0;
        } else {
            if (_caractere == " ") {
                _ultimo_espaco = i;
            }

            if (i > _inicio && scr_ui_largura_texto(string_copy(_texto, _inicio, i - _inicio + 1)) > _largura) {
                // Prefere separar palavras e divide sequências sem espaços quando necessário.
                var _fim = i;
                if (_ultimo_espaco > _inicio) {
                    _fim = _ultimo_espaco;
                }

                _linhas[array_length(_linhas)] = string_copy(_texto, _inicio, _fim - _inicio);
                _inicio = _fim;
                if (string_char_at(_texto, _fim) == " ") {
                    _inicio++;
                }
                i = _inicio - 1;
                _ultimo_espaco = 0;
            }
        }
    }

    _linhas[array_length(_linhas)] = string_copy(_texto, _inicio, string_length(_texto) - _inicio + 1);
    return _linhas;
}



/// @param {Id.Instance} _b Instância de obj_batalha que fornece os dados da interface.
// O desenho consulta o estado do combate. As mudanças de estado ficam no Step.
/// @function scr_ui_batalha
/// @description Desenha a interface completa.

function scr_ui_batalha(_b) {

    draw_set_font(fnt_matematica);
    var _visual = _b.visual_batalha;

    // A GUI cobre apenas o painel inferior. O Draw dos combatentes permanece visível acima.
    draw_set_color(UI_NOITE);

    draw_rectangle(
        0, _visual.painel_y, 640, 360,
        false
    );


    // ======================================
    // BARRAS DE VIDA
    // ======================================

    // As plataformas ficam abaixo da arte, sem cobrir os sprites desenhados na sala.
    draw_set_color(UI_METAL);
    var _posicoes = _visual.posicoes;
    for (var p = 0; p < array_length(_posicoes); p++) {
        var _posicao = _posicoes[p];
        var _base_y = _posicao.y + _posicao.tamanho / 2 + 1;
        var _raio = _posicao.tamanho / 2 + 17;
        if (_base_y < _visual.painel_y - 1) {
            draw_ellipse(_posicao.x - _raio, _base_y, _posicao.x + _raio,
                min(_base_y + 8, _visual.painel_y - 1), false);
        }
    }
    draw_set_color(UI_METAL);
    draw_line(0, _visual.painel_y, 640, _visual.painel_y);

    scr_ui_barra_hp(
        _visual.jogador.barra_x, _visual.jogador.barra_y, 220, 12,
        _b.jogador_hp,
        _b.jogador_hp_max,
        "Jogador"
    );

    scr_ui_barra_hp(
        _visual.inimigo.barra_x, _visual.inimigo.barra_y, 220, 12,
        _b.inimigo_hp,
        _b.inimigo_hp_max,
        _b.nome_inimigo
    );


    // ======================================
    // ESTADO: ESCOLHER HABILIDADE
    // ======================================

    if (_b.estado == "ESCOLHER_HABILIDADE") {

        draw_set_color(UI_MARFIM);

        scr_ui_texto(20, 166, "Escolha uma habilidade", 1.1);
        draw_set_color(UI_PERGAMINHO);
        scr_ui_texto(20, 190, "Use 1 a 4, as setas e Enter, ou clique.", 0.85);

        for (var i = 0; i < 4; i++) {

            var _x = _visual.habilidade_x + (i mod 2) * _visual.habilidade_passo_x;
            var _y = _visual.habilidade_y + floor(i / 2) * _visual.habilidade_passo_y;

            scr_ui_botao(
                _x, _y, _visual.habilidade_w, _visual.habilidade_h,
                string(i + 1) + " - " +
                _b.habilidades[i].nome,
                _b.menu_selecionado == i
            );
        }

        if (_b.texto_resultado != "") {

            draw_set_color(UI_OURO);
            scr_ui_texto_caixa(20, 315, _b.texto_resultado, 600, 38);
        }
    }


    // ======================================
    // ESTADO: QUESTAO / RESPOSTA
    // ======================================

    if (
        _b.estado == "MOSTRAR_QUESTAO" ||
        _b.estado == "RESPONDER"
    ) {

        if (!is_undefined(_b.questao_atual)) {

            draw_set_color(UI_MARFIM);

            scr_ui_texto(
                20, 157,
                "Habilidade: " +
                _b.habilidades[
                    _b.habilidade_selecionada
                ].nome
            );

            // Caixa da questão
            draw_set_color(UI_METAL);

            draw_rectangle(
                20, 179, 620, 235,
                false
            );

            draw_set_color(UI_PERGAMINHO);

            draw_rectangle(
                22, 181, 618, 233,
                false
            );

            draw_set_color(UI_TINTA);

            scr_ui_texto_caixa(35, 183, _b.questao_atual.enunciado, 565, 48);

            // Alternativas
            for (var i = 0; i < 4; i++) {

                var _col = i mod 2;
                var _lin = floor(i / 2);

                var _x = 20 + _col * 310;
                var _y = _visual.alternativa_y + _lin * _visual.alternativa_passo;

                var _letra = chr(65 + i);

                scr_ui_botao(
                    _x, _y, 290, _visual.alternativa_h,
                    _letra + ") " + _b.alternativas_atual[i].texto,
                    false
                );
            }

            draw_set_color(UI_MARFIM);

            scr_ui_texto(
                20, 330,
                "Pressione A, B, C ou D, ou clique em uma alternativa."
            );
        }
    }


    // ======================================
    // ESTADO: ANIMAR ATAQUE
    // ======================================

    if (_b.estado == "ANIMAR_ATAQUE") {

        draw_set_color(UI_OURO);

        scr_ui_texto(
            230, 195,
            "Ataque executado!"
        );

        scr_ui_texto(
            230, 225,
            _b.habilidades[
                _b.habilidade_selecionada
            ].nome
        );
    }


    // ======================================
    // ESTADO: RESOLUCAO
    // ======================================

    if (_b.estado == "MOSTRAR_RESOLUCAO") {

        // Caixa
        draw_set_color(UI_METAL);

        draw_rectangle(
            20, 156, 620, 349,
            false
        );

        draw_set_color(UI_PERGAMINHO);

        draw_rectangle(
            22, 158, 618, 347,
            false
        );

        // Resultado em tinta escura para manter contraste sobre o pergaminho.
        draw_set_color(UI_TINTA);

        scr_ui_texto(
            35, 170,
            _b.texto_resultado
        );

        // O Step já mediu as linhas ao processar a resposta, então o Draw GUI só percorre a página atual.
        // Cada página reserva espaço para o resultado e a confirmação.
        draw_set_color(UI_TINTA);
        var _inicio = _b.pagina_resolucao * _b.linhas_por_pagina;
        var _total = array_length(_b.linhas_resolucao);
        var _fim = min(_inicio + _b.linhas_por_pagina, _total);

        for (var i = _inicio; i < _fim; i++) {
            scr_ui_texto(35, _visual.resolucao_y + (i - _inicio) * _b.altura_linha_resolucao, _b.linhas_resolucao[i]);
        }

        scr_ui_texto(35, _visual.continuar_y + 4, "Página " + string(_b.pagina_resolucao + 1) +
            "/" + string(ceil(_total / _b.linhas_por_pagina)));

        var _rotulo = "Continuar";
        if (_fim < _total) {
            _rotulo = "Próxima página";
        }
        scr_ui_texto(155, _visual.continuar_y + 4, "Enter ou barra de espaço");
        scr_ui_botao(390, _visual.continuar_y, 210, _visual.continuar_h, _rotulo, false);
    }

    if (_b.estado == "SEM_QUESTOES") {
        draw_set_color(UI_MARFIM);
        scr_ui_texto_quebrado(35, 185,
            "Não há mais questões disponíveis nesta batalha." + "\n" +
            "Pressione Enter para voltar ao mapa.",
            22, 565
        );
    }


    // ======================================
    // ESTADO: TURNO DO INIMIGO
    // ======================================

    if (_b.estado == "TURNO_INIMIGO") {

        draw_set_color(make_color_rgb(248, 133, 142));

        scr_ui_texto(
            240, 195,
            _b.nome_inimigo + " está atacando!"
        );
    }


    // ======================================
    // ESTADO: VITORIA
    // ======================================

    if (_b.estado == "VITORIA") {

        draw_set_color(UI_OURO);

        scr_ui_texto(
            260, 182,
            "Vitória!"
        );

        draw_set_color(UI_MARFIM);

        scr_ui_texto(
            210, 214,
            "Você venceu a batalha!"
        );

        scr_ui_texto(
            210, 248,
            "Pressione Enter ou clique para continuar."
        );
    }


    // ======================================
    // ESTADO: DERROTA
    // ======================================

    if (_b.estado == "DERROTA") {

        draw_set_color(make_color_rgb(248, 133, 142));

        scr_ui_texto(
            260, 182,
            "Derrota!"
        );

        draw_set_color(UI_MARFIM);

        scr_ui_texto(
            210, 214,
            "Você perdeu a batalha."
        );

        scr_ui_texto(
            210, 248,
            "Pressione Enter ou clique para continuar."
        );
    }
}
