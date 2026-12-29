-- sim2026npc/src/items.lua
-- Регистрация предметов: sim_egg_3d, sim_egg_sprite, sim_scepter

local function spawn_npc(itemstack, user, pointed_thing, npc_type)
    if pointed_thing.type ~= "node" then return itemstack end
    local pos = vector.new(pointed_thing.above.x, pointed_thing.above.y, pointed_thing.above.z)
    local name = sim2026npc.registry.random_name()
    local id = sim2026npc.registry.register(pos, name, npc_type)

    local entity_name = (npc_type == "3d") and "sim2026npc:npc_3d" or "sim2026npc:npc_sprite"

    -- Спавним сущность БЕЗ staticdata
    core.add_entity(pos, entity_name, core.serialize({ id = id }))

    -- Спрайт-скин для спрайтового NPC применяется в sim_core.lua
    -- в блоке _sim_initialized (первый тик после активации).

    if not core.is_creative_enabled(user:get_player_name()) then
        itemstack:take_item()
    end
    return itemstack
end

local function try_despawn(itemstack, user, pointed_thing)
    if pointed_thing.type == "object" then
        local lua_entity = pointed_thing.ref:get_luaentity()
        if lua_entity and (lua_entity.name == "sim2026npc:npc_3d" or lua_entity.name == "sim2026npc:npc_sprite") then
            sim2026npc.despawn_entity(lua_entity)
        end
    end
    return itemstack
end

-- 1. Яйцо 3D
core.register_craftitem("sim2026npc:sim_egg_3d", {
    description = "Яйцо NPC (3D)",
    inventory_image = "sim_egg_3d.png",
    stack_max = 99,
    on_place = function(itemstack, user, pointed_thing) return spawn_npc(itemstack, user, pointed_thing, "3d") end,
    on_use = try_despawn,
})

-- 2. Яйцо Спрайт
core.register_craftitem("sim2026npc:sim_egg_sprite", {
    description = "Яйцо NPC (Спрайт)",
    inventory_image = "sim_egg_sprite.png",
    stack_max = 99,
    on_place = function(itemstack, user, pointed_thing) return spawn_npc(itemstack, user, pointed_thing, "sprite") end,
    on_use = try_despawn,
})

-- 3. Скипетр
core.register_tool("sim2026npc:sim_scepter", {
    description = "Скипетр Командования",
    inventory_image = "sim_scepter.png",
    wield_image = "sim_scepter.png",
    stack_max = 1,
    -- Правый клик скипетром:
    -- - по нашему NPC: меню открывает entity.on_rightclick (см. sim_core.lua),
    --   поэтому здесь выходим сразу (иначе сработает и showchunk).
    -- - по любому другому (нода, воздух, чужая сущность): показываем чанк.
    on_place = function(itemstack, user, pointed_thing)
        if pointed_thing.type == "object" then
            local ref = pointed_thing.ref
            if ref then
                local lua_entity = ref:get_luaentity()
                if lua_entity and (lua_entity.name == "sim2026npc:npc_3d"
                                   or lua_entity.name == "sim2026npc:npc_sprite") then
                    return itemstack
                end
            end
        end

        local center = user:get_pos()
        if pointed_thing.type == "node" and pointed_thing.under then
            center = pointed_thing.under
        elseif pointed_thing.type == "object" and pointed_thing.ref then
            center = pointed_thing.ref:get_pos()
        end

        local chunk_mod = sim2026npc.drawchunk
        if chunk_mod and chunk_mod.show then
            chunk_mod.show(user, center)
        end
        return itemstack
    end,
})