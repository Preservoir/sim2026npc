-- sim2026npc/src/items.lua
-- Регистрация предметов: sim_egg_3d, sim_egg_sprite, sim_scepter

local function spawn_npc(itemstack, user, pointed_thing, npc_type)
    if pointed_thing.type ~= "node" then return itemstack end
    local pos = vector.new(pointed_thing.above.x, pointed_thing.above.y, pointed_thing.above.z)
    local name = sim2026npc.registry.random_name()
    local id = sim2026npc.registry.register(pos, name, npc_type)
    
    local entity_name = (npc_type == "3d") and "sim2026npc:npc_3d" or "sim2026npc:npc_sprite"
    
    -- Спавним сущность БЕЗ staticdata
    local obj = core.add_entity(pos, entity_name)
    
    if obj then
        -- Ждем 1 тик, чтобы x_mob_core создал таблицу сущности, и присваиваем ID напрямую
        core.after(0, function()
            local lua_entity = obj:get_luaentity()
            if lua_entity then
                lua_entity.id = id 
                if npc_type == "sprite" then
                    sim2026npc.sprite.apply(lua_entity, "sim_guy1.png")
                end
            end
        end)
    end
    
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
    -- Меню открывается через on_rightclick самой сущности в sim_core.lua
})
