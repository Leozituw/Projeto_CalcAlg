/// @description Create de obj_player — inicializa o movimento do avatar de exploração.
// move_speed mede o deslocamento em pixels por Step; move_x e move_y guardam a direção.
// Velocidade do jogador
move_speed = 3;

// Direção iniciala
move_x = 0;
move_y = 0;

// Controle global
// Ao recriar o avatar, a condição preserva o valor global que já existir.
if (!variable_global_exists("battle_active")) {
    global.battle_active = false;
}

/// Avança em um eixo após testar a máscara na posição proposta.
/// @param {Real} _dx Deslocamento horizontal deste subpasso.
/// @param {Real} _dy Deslocamento vertical deste subpasso.
/// Apenas um eixo deve receber deslocamento por chamada.
mover_eixo = function(_dx, _dy) {
    if (_dx == 0 && _dy == 0) {
        return;
    }

    if (!place_meeting(x + _dx, y + _dy, obj_wall)) {
        x += _dx;
        y += _dy;
        return;
    }

    // Aproveita a parte livre do subpasso sem recuar nem arredondar a posição.
    // Cinco divisões limitam a folga a 1/32 do subpasso, na precisão da máscara.
    var _livre = 0;
    var _bloqueado = 1;
    repeat (5) {
        var _meio = (_livre + _bloqueado) / 2;
        if (place_meeting(x + _dx * _meio, y + _dy * _meio, obj_wall)) {
            _bloqueado = _meio;
        } else {
            _livre = _meio;
        }
    }

    x += _dx * _livre;
    y += _dy * _livre;
};
