
/// @param {String} _habilidade Tema escolhido no menu.
/// @param {Real} _dificuldade Nível desejado neste turno.
/// @param {Array} _usadas IDs das questões já apresentadas neste encontro.
/// @returns {Struct|Undefined} Uma questão elegível ou undefined quando o tema se esgota.
/// @function scr_selecionar_questao
/// @description Seleciona uma questão por habilidade e dificuldade.
///
/// Retorna uma struct com a questão ou undefined.

function scr_selecionar_questao(_habilidade, _dificuldade, _usadas) {

    var _total = array_length(global.questoes);

    // Procura questões disponíveis
    var _candidatas = [];

    var _menor_diferenca = 999;

    for (var i = 0; i < _total; i++) {

        var _q = global.questoes[i];

        if (_q.habilidade != _habilidade) {
            continue;
        }

        // Verifica se já foi utilizada
        var _usada = false;

        for (
            var j = 0;
            j < array_length(_usadas);
            j++
        ) {

            if (_usadas[j] == _q.id) {
                _usada = true;
                break;
            }
        }

        if (_usada) {
            continue;
        }

        // Guardar apenas os empates da menor distância preserva a preferência sem exigir ordenação.
        // Prioriza a dificuldade mais próxima
        var _diferenca = abs(_q.dificuldade - _dificuldade);

        if (_diferenca < _menor_diferenca) {

            _menor_diferenca = _diferenca;
            _candidatas = [_q];

        }
        else if (_diferenca == _menor_diferenca) {

            var _n = array_length(_candidatas);
            _candidatas[_n] = _q;
        }
    }

    if (array_length(_candidatas) == 0) {
        return undefined;
    }

    return _candidatas[irandom(array_length(_candidatas) - 1)];
}


/// @param {Struct} _questao Registro do banco com as alternativas em ordem original.
/// @returns {Struct} Array embaralhado e novo índice da resposta correta.
/// @function scr_embaralhar_alternativas
/// @description Embaralha as alternativas e recalcula a resposta correta.

function scr_embaralhar_alternativas(_questao) {

    var _alternativas = [];

    // Copia as alternativas com seus índices originais
    for (var i = 0; i < 4; i++) {

        _alternativas[i] = {
            texto: _questao.alternativas[i],
            original: i
        };
    }

    // Cada troca escolhe entre as posições ainda não fixadas, inclusive a posição atual.
    // Fisher-Yates Shuffle
    for (var i = 3; i > 0; i--) {

        var _j = irandom(i);

        var _temp = _alternativas[i];

        _alternativas[i] = _alternativas[_j];

        _alternativas[_j] = _temp;
    }

    // Comparar índices originais mantém a identidade de cada alternativa mesmo se dois textos coincidirem.
    // Descobre a nova posição da resposta correta
    var _novo_indice = -1;

    for (var i = 0; i < 4; i++) {

        if (
            _alternativas[i].original ==
            _questao.indice_correto
        ) {

            _novo_indice = i;
            break;
        }
    }

    return {
        alternativas: _alternativas,
        indice_correto: _novo_indice
    };
}
