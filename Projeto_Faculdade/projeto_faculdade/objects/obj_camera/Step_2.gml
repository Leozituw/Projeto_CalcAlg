/// @description End Step de obj_camera — acompanha o jogador após a atualização do movimento.
var _jogador = instance_find(obj_player, 0);
if (_jogador != noone) {
    // A primeira posição válida é direta, inclusive se a inicialização da sala moveu o jogador.
    acompanhar_jogador(_jogador, camera_inicializada);
    camera_inicializada = true;
} else {
    // Se o jogador for recriado, a câmera se alinha à nova posição sem percorrer o mapa.
    camera_inicializada = false;
}
