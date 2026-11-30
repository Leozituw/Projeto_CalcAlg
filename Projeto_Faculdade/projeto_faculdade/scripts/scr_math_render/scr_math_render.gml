/// @function scr_math_layout(_expressao, _alternativa, _escala)
/// @description Mede a expressão na fonte matemática. Guarde o resultado para reutilizá-lo no Draw GUI.
/// @param _expressao Texto, array de elementos em linha ou struct de fração ou potência.
/// @param {String} _alternativa Texto exibido se a estrutura não puder ser medida.
/// @param {Real} _escala Tamanho desejado em relação à fonte do recurso.
/// @returns {Struct} Caixa com largura, altura e posições relativas dos elementos.
function scr_math_layout(_expressao, _alternativa, _escala = 1) {
    var _fonte_anterior = draw_get_font();
    draw_set_font(fnt_matematica);

    var _tamanho = max(0.1, _escala);
    var _caixa = scr_math_medir_no(_expressao, _tamanho, 0);
    if (is_undefined(_caixa)) {
        _caixa = scr_math_medir_no(_alternativa, _tamanho, 0);
    }

    draw_set_font(_fonte_anterior);
    return _caixa;
}


/// @function scr_math_medir_no(_no, _escala, _profundidade)
/// @param _no Elemento da expressão a medir, com a fonte matemática já ativa.
/// @param {Real} _escala Escala local do elemento.
/// @param {Real} _profundidade Profundidade na árvore, limitada para proteger contra ciclos.
/// @returns {Struct|Undefined} Caixa medida ou undefined para uma estrutura inválida.
function scr_math_medir_no(_no, _escala, _profundidade) {
    if (_profundidade >= 16) {
        return undefined;
    }

    // Todas as posições são locais à caixa. A linha de base alinha caixas de alturas diferentes.
    var _caixa = {
        largura: 0, altura: 0, linha_base: 0,
        texto: "", escala: _escala, partes: [],
        barra_y: -1, barra_altura: 0
    };
    var _nivel = _profundidade + 1;
    var _em = scr_ui_altura_texto("Ágj") * _escala;

    if (is_string(_no)) {
        _caixa.texto = _no;
        _caixa.largura = scr_ui_largura_texto(_no) * _escala;
        _caixa.altura = scr_ui_altura_texto(_no) * _escala;
        _caixa.linha_base = min(_caixa.altura, _em * 0.78);
        return _caixa;
    }

    if (is_array(_no)) {
        var _abaixo = 0;
        for (var i = 0; i < array_length(_no); i++) {
            var _parte = scr_math_medir_no(_no[i], _escala, _nivel);
            if (is_undefined(_parte)) {
                return undefined;
            }

            _caixa.partes[i] = { caixa: _parte, x: _caixa.largura, y: 0 };
            _caixa.largura += _parte.largura;
            _caixa.linha_base = max(_caixa.linha_base, _parte.linha_base);
            _abaixo = max(_abaixo, _parte.altura - _parte.linha_base);
        }

        // Com a linha de base comum definida, só falta ajustar a altura de cada parte.
        for (var j = 0; j < array_length(_caixa.partes); j++) {
            var _posicao = _caixa.partes[j];
            _posicao.y = _caixa.linha_base - _posicao.caixa.linha_base;
        }
        _caixa.altura = _caixa.linha_base + _abaixo;
        return _caixa;
    }

    if (!is_struct(_no) || !struct_exists(_no, "tipo")) {
        return undefined;
    }

    switch (_no.tipo) {
        case "fracao":
            if (!struct_exists(_no, "numerador") || !struct_exists(_no, "denominador")) {
                return undefined;
            }

            var _num = scr_math_medir_no(_no.numerador, _escala, _nivel);
            var _den = scr_math_medir_no(_no.denominador, _escala, _nivel);
            if (is_undefined(_num) || is_undefined(_den)) {
                return undefined;
            }

            // A maior caixa define a largura da barra. A folga separa a barra dos glifos.
            var _folga = _em * 0.15;
            _caixa.largura = max(_num.largura, _den.largura) + 2 * _folga;
            _caixa.barra_y = _num.altura + _folga;
            _caixa.barra_altura = _em * 0.06;
            var _den_y = _caixa.barra_y + _caixa.barra_altura + _folga;
            _caixa.altura = _den_y + _den.altura;
            _caixa.linha_base = min(_caixa.altura, _caixa.barra_y + _em * 0.25);
            _caixa.partes = [
                { caixa: _num, x: (_caixa.largura - _num.largura) / 2, y: 0 },
                { caixa: _den, x: (_caixa.largura - _den.largura) / 2, y: _den_y }
            ];
            return _caixa;

        case "potencia":
            if (!struct_exists(_no, "base") || !struct_exists(_no, "expoente")) {
                return undefined;
            }

            var _base = scr_math_medir_no(_no.base, _escala, _nivel);
            var _exp = scr_math_medir_no(_no.expoente, _escala * 0.72, _nivel);
            if (is_undefined(_base) || is_undefined(_exp)) {
                return undefined;
            }

            // A base desce o suficiente para o expoente terminar acima da linha de base.
            var _base_y = max(0, _exp.altura - _base.linha_base * 0.45);
            var _exp_x = _base.largura + _em * 0.06;
            _caixa.largura = _exp_x + _exp.largura;
            _caixa.altura = max(_base_y + _base.altura, _exp.altura);
            _caixa.linha_base = _base_y + _base.linha_base;
            _caixa.partes = [
                { caixa: _base, x: 0, y: _base_y },
                { caixa: _exp, x: _exp_x, y: 0 }
            ];
            return _caixa;
    }

    return undefined;
}


/// @function scr_math_render(_caixa, _x, _y, _largura, _altura)
/// @description Desenha uma caixa medida no Draw GUI, reduzindo-a proporcionalmente para caber.
/// @param {Struct} _caixa Resultado de scr_math_layout.
/// @param {Real} _x Limite esquerdo da área na GUI.
/// @param {Real} _y Limite superior da área na GUI.
/// @param {Real} _largura Largura disponível.
/// @param {Real} _altura Altura disponível.
function scr_math_render(_caixa, _x, _y, _largura, _altura) {
    if (is_undefined(_caixa) || _largura <= 0 || _altura <= 0) {
        return;
    }

    var _ajuste = min(1, _largura / max(1, _caixa.largura), _altura / max(1, _caixa.altura));
    var _fonte_anterior = draw_get_font();
    var _horizontal_anterior = draw_get_halign();
    var _vertical_anterior = draw_get_valign();

    draw_set_font(fnt_matematica);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    scr_math_desenhar_no(_caixa, _x, _y, _ajuste);
    draw_set_valign(_vertical_anterior);
    draw_set_halign(_horizontal_anterior);
    draw_set_font(_fonte_anterior);
}


/// @function scr_math_desenhar_no(_caixa, _x, _y, _ajuste)
/// @param {Struct} _caixa Caixa medida e pronta para desenho.
/// @param {Real} _x Origem horizontal da caixa.
/// @param {Real} _y Origem vertical da caixa.
/// @param {Real} _ajuste Fator comum aplicado às posições, aos glifos e à barra.
function scr_math_desenhar_no(_caixa, _x, _y, _ajuste) {
    if (_caixa.texto != "") {
        var _escala_final = _caixa.escala * _ajuste;
        scr_ui_texto(_x, _y, _caixa.texto, _escala_final);
    }

    if (_caixa.barra_y >= 0) {
        var _topo = _y + _caixa.barra_y * _ajuste;
        draw_rectangle(_x, _topo, _x + _caixa.largura * _ajuste,
            _topo + _caixa.barra_altura * _ajuste, false);
    }

    for (var i = 0; i < array_length(_caixa.partes); i++) {
        var _parte = _caixa.partes[i];
        scr_math_desenhar_no(_parte.caixa, _x + _parte.x * _ajuste, _y + _parte.y * _ajuste, _ajuste);
    }
}
