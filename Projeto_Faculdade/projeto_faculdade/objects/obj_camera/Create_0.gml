/// @description Create de obj_camera — configura a vista de 320 × 180 usada na exploração.
cam = camera_create_view(0, 0, 320, 180);
view_camera[0] = cam;
view_visible[0] = true;

// O primeiro End Step confirma a posição depois de toda a inicialização da sala.
camera_inicializada = false;

/// Posiciona a vista no jogador, com suavização somente durante a exploração.
/// @param {Id.Instance} _jogador Instância válida de obj_player.
/// @param {Bool} _suavizar Permite antecipação do movimento e interpolação.
acompanhar_jogador = function(_jogador, _suavizar) {
    var _largura = camera_get_view_width(cam);
    var _altura = camera_get_view_height(cam);
    var _alvo_x = _jogador.x - _largura / 2;
    var _alvo_y = _jogador.y - _altura / 2;

    if (_suavizar) {
        var _antecipacao = 24;
        _alvo_x += _jogador.move_x * _antecipacao;
        _alvo_y += _jogador.move_y * _antecipacao;
    }

    // A borda da sala limita o centro. Em um eixo menor que a vista, a origem fica em zero.
    _alvo_x = clamp(_alvo_x, 0, max(0, room_width - _largura));
    _alvo_y = clamp(_alvo_y, 0, max(0, room_height - _altura));

    if (_suavizar) {
        var _suavidade = 0.08;
        _alvo_x = lerp(camera_get_view_x(cam), _alvo_x, _suavidade);
        _alvo_y = lerp(camera_get_view_y(cam), _alvo_y, _suavidade);
    }

    // A posição real da câmera serve de ponto de partida para a próxima interpolação.
    camera_set_view_pos(cam, _alvo_x, _alvo_y);
};

// Em rm_game, o jogador é criado primeiro. Posiciona antes que a sala possa ser desenhada.
var _jogador = instance_find(obj_player, 0);
if (_jogador != noone) {
    acompanhar_jogador(_jogador, false);
}
