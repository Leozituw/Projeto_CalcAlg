/// @param {String} _id Identificador estável e único da questão.
/// @param {String} _habilidade Tema associado à habilidade.
/// @param {Real} _dificuldade Nível inteiro de 1 a 3.
/// @param {String} _enunciado Texto apresentado antes das alternativas.
/// @param {Array} _alternativas Quatro textos na ordem original.
/// @param {Real} _indice_correto Índice original, de 0 a 3.
/// @param {String} _resolucao Explicação exibida após a resposta.
/// @function adicionar_questao
/// @description Cadastra uma questão no banco global.
///
/// id: identificador único e permanente, independente da ordem do cadastro.
/// habilidade: "funcoes", "limites", "derivadas" ou "integrais"
/// dificuldade: 1 (fácil), 2 (médio), 3 (difícil)
/// alternativas: array com quatro textos
/// indice_correto: 0, 1, 2 ou 3

function adicionar_questao(
    _id,
    _habilidade,
    _dificuldade,
    _enunciado,
    _alternativas,
    _indice_correto,
    _resolucao
) {
    // IDs repetidos comprometeriam o histórico da batalha.
    for (var i = 0; i < array_length(global.questoes); i++) {
        if (global.questoes[i].id == _id) {
            show_debug_message("ERRO: ID de questão repetido: " + string(_id));
            return;
        }
    }

    // A struct reúne os dados da questão. A posição no array serve só para percorrer o banco.
    var _questao = {
        id: _id,
        habilidade: _habilidade,
        dificuldade: _dificuldade,
        enunciado: _enunciado,
        alternativas: _alternativas,
        indice_correto: _indice_correto,
        resolucao: _resolucao
    };

    global.questoes[array_length(global.questoes)] = _questao;
}


/// @returns {Bool} Verdadeiro quando todos os registros passam nas verificações de formato.
// A validação estrutural não substitui a revisão matemática do enunciado e da resposta.
/// @function validar_banco_questoes
/// @description Verifica os dados cadastrados.

function validar_banco_questoes() {

    var _total = array_length(global.questoes);
    var _erros = 0;

    for (var i = 0; i < _total; i++) {

        var _q = global.questoes[i];
        var _valida = true;

        // Verifica habilidade
        if (
            _q.habilidade != "funcoes" &&
            _q.habilidade != "limites" &&
            _q.habilidade != "derivadas" &&
            _q.habilidade != "integrais"
        ) {
            show_debug_message(
                "ERRO: Questão " + string(i) +
                " possui habilidade inválida."
            );
            _valida = false;
        }

        // Verifica dificuldade
        if (_q.dificuldade < 1 || _q.dificuldade > 3) {
            show_debug_message(
                "ERRO: Questão " + string(i) +
                " possui dificuldade inválida."
            );
            _valida = false;
        }

        // Verifica enunciado
        if (string_length(string(_q.enunciado)) <= 0) {
            show_debug_message(
                "ERRO: Questão " + string(i) +
                " possui enunciado vazio."
            );
            _valida = false;
        }

        // Verifica alternativas
        if (array_length(_q.alternativas) != 4) {

            show_debug_message(
                "ERRO: Questão " + string(i) +
                " precisa ter exatamente 4 alternativas."
            );

            _valida = false;

        } else {

            for (var j = 0; j < 4; j++) {

                if (
                    string_length(
                        string(_q.alternativas[j])
                    ) <= 0
                ) {

                    show_debug_message(
                        "ERRO: Questão " + string(i) +
                        " possui alternativa vazia."
                    );

                    _valida = false;
                }
            }
        }

        // Verifica índice correto
        if (
            _q.indice_correto < 0 ||
            _q.indice_correto > 3 ||
            floor(_q.indice_correto) != _q.indice_correto
        ) {

            show_debug_message(
                "ERRO: Questão " + string(i) +
                " possui índice correto inválido."
            );

            _valida = false;
        }

        // Verifica resolução
        if (string_length(string(_q.resolucao)) <= 0) {

            show_debug_message(
                "ERRO: Questão " + string(i) +
                " possui resolução vazia."
            );

            _valida = false;
        }

        if (!_valida) {
            _erros++;
        }
    }

    show_debug_message(
        "BANCO DE QUESTÕES: " + string(_total) +
        " questões cadastradas. Erros: " + string(_erros)
    );

    return _erros == 0;
}

/// @function scr_carregar_banco_questoes
/// @description Inicializa o banco em memória e valida o cadastro após a última questão.
function scr_carregar_banco_questoes() {

    // Inicializa o banco
    global.questoes = [];

    // ==========================================
    // 1. FUNÇÕES
    // ==========================================

    // CADASTRE SUAS QUESTÕES DE FUNÇÕES AQUI


    // ==========================================
    // 2. LIMITES
    // ==========================================

    // CADASTRE SUAS QUESTÕES DE LIMITES AQUI


    // ==========================================
    // 3. DERIVADAS
    // ==========================================

    // CADASTRE SUAS QUESTÕES DE DERIVADAS AQUI


    // ==========================================
    // 4. INTEGRAIS
    // ==========================================

    // CADASTRE SUAS QUESTÕES DE INTEGRAIS AQUI


    // ==========================================
    // EXEMPLO - APAGAR
    // ==========================================

    adicionar_questao(
        "funcoes_exemplo_001",
        "funcoes",
        1,
        "Dada a função f(x) = x + 3, qual é o valor de f(2)?",
        [
            "3",
            "4",
            "5",
            "6"
        ],
        2,
        "Passo 1: Identifique a regra da função, f(x) = x + 3.\n\n" +
        "Passo 2: Substitua x por 2 na expressão.\n" +
        "f(2) = 2 + 3\n\n" +
        "Passo 3: Some 2 e 3.\n" +
        "f(2) = 5.\n\n" +
        "Resposta: 5."
    );


    // Valida o banco depois dos cadastros
    validar_banco_questoes();
}