/// @description Step de obj_enemy — detecta a aproximação do jogador e inicia o encontro.
// O bloqueio local evita disparos repetidos deste inimigo e o global impede encontros simultâneos.
if (!encountered && !global.battle_active) {

    if (instance_exists(obj_player)) {

        var _player = instance_find(obj_player, 0);

        var _distance = point_distance(
            x, y,
            _player.x, _player.y
        );

        if (_distance <= detection_range) {

            encountered = true;

            global.battle_active = true;

            // As variáveis globais transportam os dados entre salas, cujas instâncias são separadas.
            // Guarda a Room do mapa
            global.room_mapa = room;

            // Envia os dados do inimigo
            global.battle_enemy_name = enemy_name;

            global.battle_enemy_hp = enemy_hp;

            global.battle_enemy_max_hp = enemy_max_hp;

            // Vai para a batalha
            room_goto(rm_battle);
        }
    }
}