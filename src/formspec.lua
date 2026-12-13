-- sim2026npc/src/formspec.lua
-- Форма управления NPC (меню скипетра).
-- Читает текущее состояние NPC, позволяет менять действие и скин.

local S = sim2026npc
local mob_core = x_mob_core

S.formspec = {}

-- Список действий (состояний)
local ACTIONS = {
    { label = "Стоять", cmd = "stand" },
    { label = "Спать",  cmd = "sleep" },
    { label = "Работать", cmd = "work" },
}

-- Список скинов для выпадающего меню
local SKINS = {
    "sim_guy1.png",
    "sim_guy2.png",
}

-- Главная функция: открыть меню
function S.formspec.show_menu(player, lua_entity)

-- Проверка на наличие ID
    if not lua_entity.id then
        core.chat_send_player(player:get_player_name(), "[sim2026npc] Ошибка: у NPC нет ID.")
        return
    end

    local record = S.registry.get(lua_entity.id)
    if not record then
        core.chat_send_player(player:get_player_name(), "[sim2026npc] Ошибка: NPC не найден в реестре.")
        return
    end

    local pos = lua_entity.object:get_pos()
    
    -- Определяем текущий индекс действия
    local current_action_idx = 1
    for i, a in ipairs(ACTIONS) do
        if a.cmd == lua_entity.state then
            current_action_idx = i
            break
        end
    end

    -- Определяем текущий индекс скина (только для спрайтов)
    local current_skin_idx = 1
    if record.skin then
        for i, s in ipairs(SKINS) do
            if s == record.skin then
                current_skin_idx = i
                break
            end
        end
    end

    local fs = "size[10,5]"
    fs = fs .. ("label[0.5,0.5;Управление NPC: %s]"):format(record.name or "?")
    
    -- Выбор действия
    local action_labels = {}
    for _, a in ipairs(ACTIONS) do table.insert(action_labels, a.label) end
    fs = fs .. "label[0.5,1.0;Действие:]"
    fs = fs .. "dropdown[0.5,1.3;4,0.8;action;" .. table.concat(action_labels, ",") .. ";" .. current_action_idx .. "]"

    -- Координаты X, Z (только для команды "идти", но в x_mob_core NPC пока не двигается по команде, 
    -- поэтому пока оставим только смену состояния. Позже добавим движение.)
    
    -- Если это спрайтовый NPC, показываем выбор скина
    if record.type == "sprite" then
        fs = fs .. "label[0.5,2.5;Скин:]"
        fs = fs .. "dropdown[0.5,2.8;4,0.8;skin;" .. table.concat(SKINS, ",") .. ";" .. current_skin_idx .. "]"
    end

    fs = fs .. "button[7.5,4.0;2,0.8;apply;Применить]"

    -- Сохраняем ID NPC в мета-данных игрока, чтобы потом понять, кого мы меняем
    player:get_meta():set_string("sim2026npc_menu_id", lua_entity.id)

    core.show_formspec(player:get_player_name(), "sim2026npc:menu", fs)
end

-- Обработчик нажатий
core.register_on_player_receive_fields(function(player, formname, fields)
    if formname ~= "sim2026npc:menu" then return false end

    if fields.apply then
        local id = player:get_meta():get_string("sim2026npc_menu_id")
        local entity = S.registry.get(id)
        local lua_entity = nil
        
        -- Ищем активную сущность по ID (используем глобальную таблицу actors или ищем в luaentities)
        for _, obj in pairs(core.luaentities) do
            if obj.id == id and (obj.name == "sim2026npc:npc_3d" or obj.name == "sim2026npc:npc_sprite") then
                lua_entity = obj
                break
            end
        end

        if not lua_entity then
            core.chat_send_player(player:get_player_name(), "[sim2026npc] NPC не найден в мире.")
            return true
        end

        -- 1. Применяем действие
        if fields.action then
            local selected_action
            for _, a in ipairs(ACTIONS) do
                if a.label == fields.action then
                    selected_action = a.cmd
                    break
                end
            end
            
            if selected_action then
                lua_entity.state = selected_action
                if lua_entity.custom_states and lua_entity.custom_states[selected_action] then
                    lua_entity.custom_states[selected_action].enter(lua_entity)
                end
            end
        end

        -- 2. Применяем скин (если есть и если это спрайт)
        if fields.skin and S.registry.get(id).type == "sprite" then
            S.registry.set_skin(id, fields.skin)
            S.sprite.apply(lua_entity, fields.skin)
        end

        core.chat_send_player(player:get_player_name(), 
            ("[sim2026npc] NPC %s обновлен."):format(S.registry.get(id).name or "?"))
    end

    return true
end)