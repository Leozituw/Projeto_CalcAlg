/// @description Step de obj_player — lê WASD e move o avatar pelo mapa.
// obj_wall fornece a máscara de colisão. Ele não precisa de eventos GML para bloquear o movimento.
// Controle global
if (!global.battle_active) {
    // Captura os comandos
    move_x = keyboard_check(ord("D")) - keyboard_check(ord("A"));
    move_y = keyboard_check(ord("S")) - keyboard_check(ord("W"));
    
    // Dividir pelo comprimento mantém a mesma velocidade na diagonal e em um único eixo.
    // Normaliza a diagonal
    var _length = point_distance(0, 0, move_x, move_y);
    
    if (_length > 0) {
        move_x /= _length;
        move_y /= _length;
    }
    
    // Subpassos de até um pixel por eixo verificam o trajeto, inclusive em diagonais.
    // Resolver X e depois Y em cada subpasso deixa o eixo livre deslizar junto à parede.
    var _dx = move_x * move_speed;
    var _dy = move_y * move_speed;
    var _passos = ceil(max(abs(_dx), abs(_dy)));
    if (_passos > 0) {
        var _passo_x = _dx / _passos;
        var _passo_y = _dy / _passos;
        repeat (_passos) {
            mover_eixo(_passo_x, 0);
            mover_eixo(0, _passo_y);
        }
    }
}
