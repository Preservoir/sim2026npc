-- sim2026npc/src/formspec.lua
-- Форма управления NPC (меню скипетра).

local S = sim2026npc

S.formspec = {}

local SKINS = {
    "sim_guy1.png",
    "sim_guy2.png",
}

function S.formspec.show_menu(player, lua_entity)
    if not lua_entity.id then
        core.chat_send_player(player:get_player_name(), "[sim2026npc] Ошибка: у NPC нет ID.")
        return
    end

    local record = S.registry.get(lua_entity.id)
    if not record then
        core.chat_send_player(player:get_player_name(), "[sim2026npc] Ошибка: NPC не найден в реестре.")
        return
    end

    -- Ищем текущий индекс действия в нашем глобальном списке
    local current_action_idx = 1
    for i, action in ipairs(S.actions) do
        if action == lua_entity.state then
            current_action_idx = i
            break
        end
    end

    -- Определяем текущий индекс скина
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
    
    -- Выбор действия (используем S.actions напрямую)
    fs = fs .. "label[0.5,1.0;Действие:]"
    fs = fs .. "dropdown[0.5,1.3;4,0.8;action;" .. table.concat(S.actions, ",") .. ";" .. current_action_idx .. "]"

    -- Если это спрайтовый NPC, показываем выбор скина
    if record.type == "sprite" then
        fs = fs .. "label[0.5,2.5;Скин:]"
        fs = fs .. "dropdown[0.5,2.8;4,0.8;skin;" .. table.concat(SKINS, ",") .. ";" .. current_skin_idx .. "]"
    end

    fs = fs .. "button[7.5,4.0;2,0.8;apply;Применить]"

    player:get_meta():set_string("sim2026npc_menu_id", lua_entity.id)
    core.show_formspec(player:get_player_name(), "sim2026npc:menu", fs)
end

core.register_on_player_receive_fields(function(player, formname, fields)
    if formname ~= "sim2026npc:menu" then return false end

    if fields.apply then
        local id = player:get_meta():get_string("sim2026npc_menu_id")
        local lua_entity = nil
        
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

        -- 1. Применяем действие (действие — это и есть имя трека)
        if fields.action then
            local selected_action = fields.action
            lua_entity.state = selected_action
            if lua_entity.custom_states and lua_entity.custom_states[selected_action] then
                lua_entity.custom_states[selected_action].enter(lua_entity)
            end
        end

        -- 2. Применяем скин
        if fields.skin and S.registry.get(id).type == "sprite" then
            S.registry.set_skin(id, fields.skin)
            S.sprite.apply(lua_entity, fields.skin)
        end

        core.chat_send_player(player:get_player_name(), 
            ("[sim2026npc] NPC %s обновлен."):format(S.registry.get(id).name or "?"))
    end

    return true
end)
