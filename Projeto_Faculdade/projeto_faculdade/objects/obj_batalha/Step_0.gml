/// @description Step de obj_batalha — processa entradas, transições e dano do combate por turnos.
// Fluxo: habilidade → questão → resposta → ataque se houver acerto → resolução.
// Após confirmar a resolução, o jogo passa à vitória ou ao turno inimigo.
// O turno inimigo leva à derrota ou devolve o controle ao menu de habilidades.
/// ==========================================
/// CONTROLE DE TEMPO
/// ==========================================

// delta_time vem em microssegundos. A conversão mantém as pausas em segundos.
tempo_estado += delta_time / 1000000;


/// ==========================================
/// ESTADO 1: ESCOLHER HABILIDADE
/// ==========================================

if (estado == "ESCOLHER_HABILIDADE") {

    // Cada apresentação registra um ID único, então a igualdade indica que o banco acabou.
    if (array_length(questoes_usadas) == array_length(global.questoes)) {
        estado = "SEM_QUESTOES";
        tempo_estado = 0;
        exit;
    }

    var _escolha = -1;

    // Teclas numéricas
    if (keyboard_check_pressed(ord("1"))) _escolha = 0;
    if (keyboard_check_pressed(ord("2"))) _escolha = 1;
    if (keyboard_check_pressed(ord("3"))) _escolha = 2;
    if (keyboard_check_pressed(ord("4"))) _escolha = 3;

    // Navegação pelo teclado
    if (keyboard_check_pressed(vk_left)) {
        menu_selecionado = (menu_selecionado + 3) mod 4;
    }

    if (keyboard_check_pressed(vk_right)) {
        menu_selecionado = (menu_selecionado + 1) mod 4;
    }

    if (keyboard_check_pressed(vk_enter)) {
        _escolha = menu_selecionado;
    }

    // Clique do mouse
    var _mx = device_mouse_x_to_gui(0);
    var _my = device_mouse_y_to_gui(0);

    if (mouse_check_button_pressed(mb_left)) {

        // Os limites de clique acompanham as posições dos quatro botões desenhados na GUI.
        for (var i = 0; i < 4; i++) {

            var _bx = visual_batalha.habilidade_x + (i mod 2) * visual_batalha.habilidade_passo_x;
            var _by = visual_batalha.habilidade_y + floor(i / 2) * visual_batalha.habilidade_passo_y;

            if (
                _mx >= _bx &&
                _mx <= _bx + visual_batalha.habilidade_w &&
                _my >= _by &&
                _my <= _by + visual_batalha.habilidade_h
            ) {

                _escolha = i;
            }
        }
    }

    // Confirma habilidade
    if (_escolha >= 0 && _escolha < 4) {

        habilidade_selecionada = _escolha;

        var _tema = habilidades[_escolha].tema;

        // A dificuldade aumenta com o progresso
        var _dificuldade = clamp(
            ceil(turno / 2),
            1,
            3
        );

        // Sorteia a questão
        questao_atual = scr_selecionar_questao(
            _tema,
            _dificuldade,
            questoes_usadas
        );

        if (is_undefined(questao_atual)) {

            texto_resultado =
                "Nenhuma questão disponível para " +
                habilidades[_escolha].nome + ". Escolha outra habilidade.";

        } else {

            // Embaralha as alternativas
            var _embaralhadas =
                scr_embaralhar_alternativas(questao_atual);

            alternativas_atual = _embaralhadas.alternativas;

            resposta_correta =
                _embaralhadas.indice_correto;

            // Registra antes da resposta, de modo que acerto e erro consumam a mesma questão.
            questoes_usadas[array_length(questoes_usadas)] = questao_atual.id;
            estado = "MOSTRAR_QUESTAO";
            tempo_estado = 0;
        }
    }
}


/// ==========================================
/// ESTADO 2: MOSTRAR QUESTAO
/// ==========================================

if (estado == "MOSTRAR_QUESTAO") {

    // Pequena pausa antes de liberar as respostas
    if (tempo_estado >= 0.35) {

        estado = "RESPONDER";
        tempo_estado = 0;
    }
}


/// ==========================================
/// ESTADO 3: RESPONDER
/// ==========================================

if (estado == "RESPONDER") {

    var _resposta = -1;

    // Teclado A, B, C, D
    if (keyboard_check_pressed(ord("A"))) _resposta = 0;
    if (keyboard_check_pressed(ord("B"))) _resposta = 1;
    if (keyboard_check_pressed(ord("C"))) _resposta = 2;
    if (keyboard_check_pressed(ord("D"))) _resposta = 3;

    // Mouse
    var _mx = device_mouse_x_to_gui(0);
    var _my = device_mouse_y_to_gui(0);

    if (mouse_check_button_pressed(mb_left)) {

        for (var i = 0; i < 4; i++) {

            var _col = i mod 2;
            var _lin = floor(i / 2);

            var _bx = 20 + _col * 310;
            var _by = visual_batalha.alternativa_y + _lin * visual_batalha.alternativa_passo;

            if (
                _mx >= _bx &&
                _mx <= _bx + 290 &&
                _my >= _by &&
                _my <= _by + visual_batalha.alternativa_h
            ) {

                _resposta = i;
            }
        }
    }

    // Processa resposta
    if (_resposta >= 0 && _resposta < 4) {

        resposta_jogador = _resposta;

        resposta_certa = (
            resposta_jogador == resposta_correta
        );

        // Usa a letra da tela e o texto correspondente para refletir o embaralhamento.
        var _alternativa_correta = "Alternativa correta: " +
            chr(65 + resposta_correta) + ") " +
            alternativas_atual[resposta_correta].texto;

        draw_set_font(fnt_matematica);
        altura_linha_resolucao = max(18, scr_ui_altura_texto("Ágj") + 2);
        linhas_por_pagina = max(1, floor((visual_batalha.continuar_y - 6 - visual_batalha.resolucao_y) / altura_linha_resolucao));
        linhas_resolucao = scr_ui_quebrar_linhas(
            _alternativa_correta + "\n\n" + questao_atual.resolucao,
            565
        );
        pagina_resolucao = 0;

        if (resposta_certa) {

            texto_resultado = "Resposta correta! Seu ataque causou dano.";

            estado = "ANIMAR_ATAQUE";

            tempo_estado = 0;

        } else {

            texto_resultado = "Resposta incorreta. Seu ataque não causou dano.";

            proximo_estado = "TURNO_INIMIGO";

            estado = "MOSTRAR_RESOLUCAO";

            tempo_estado = 0;
        }
    }
}


/// ==========================================
/// ESTADO 4: ANIMAR ATAQUE
/// ==========================================

if (estado == "ANIMAR_ATAQUE") {

    // Aguarda a animação
    if (tempo_estado >= duracao_animacao) {

        // Aplica o dano
        // O dano só é aplicado ao concluir a animação de um acerto. O piso zero evita HP negativo.
        inimigo_hp = max(
            0,
            inimigo_hp -
            dano_habilidades[habilidade_selecionada]
        );

        // Define o próximo estado
        if (inimigo_hp <= 0) {

            proximo_estado = "VITORIA";

        } else {

            proximo_estado = "TURNO_INIMIGO";
        }

        estado = "MOSTRAR_RESOLUCAO";

        tempo_estado = 0;
    }
}


/// ==========================================
/// ESTADO 5: MOSTRAR RESOLUCAO
/// ==========================================

if (estado == "MOSTRAR_RESOLUCAO") {

    // Só aceita confirmação a partir do quadro seguinte.
    if (tempo_estado <= 0) {
        exit;
    }

    var _mx = device_mouse_x_to_gui(0);
    var _my = device_mouse_y_to_gui(0);
    var _clicou_continuar = mouse_check_button_pressed(mb_left) &&
        _mx >= 390 && _mx <= 600 && _my >= visual_batalha.continuar_y &&
        _my <= visual_batalha.continuar_y + visual_batalha.continuar_h;

    if (
        keyboard_check_pressed(vk_enter) ||
        keyboard_check_pressed(vk_space) ||
        _clicou_continuar
    ) {
        // Cada confirmação avança uma página. A última libera o estado que já foi definido.
        if ((pagina_resolucao + 1) * linhas_por_pagina < array_length(linhas_resolucao)) {
            pagina_resolucao++;
        } else {
            estado = proximo_estado;
            tempo_estado = 0;
        }
        exit;
    }
}


/// ==========================================
/// ESTADO 6: TURNO DO INIMIGO
/// ==========================================

if (estado == "TURNO_INIMIGO") {

    if (tempo_estado >= 0.7) {

        // Inimigo ataca
        jogador_hp = max(
            0,
            jogador_hp - dano_inimigo
        );

        if (jogador_hp <= 0) {

            estado = "DERROTA";

        } else {

            turno++;

            estado = "ESCOLHER_HABILIDADE";
        }

        tempo_estado = 0;
    }
}


// Mantém as telas finais por pelo menos um quadro antes de aceitar confirmação.
var _resultado_final = estado == "VITORIA" || estado == "DERROTA";
var _fim = _resultado_final || estado == "SEM_QUESTOES";
if (_fim && tempo_estado > 0) {
    // Esgotamento continua sendo confirmado por Enter. Vitória e derrota também aceitam clique.
    var _confirmou = keyboard_check_pressed(vk_enter) ||
        (_resultado_final && mouse_check_button_pressed(mb_left));
    if (_confirmou) {
        var _mapa = rm_game;
        if (variable_global_exists("room_mapa")) {
            _mapa = global.room_mapa;
        }

        // O jogador consulta esta flag no mapa. Libera o movimento antes de trocar de sala.
        // O controlador não persistente e seus temporizadores são descartados ao sair.
        global.battle_active = false;
        room_goto(_mapa);
        exit;
    }
}
