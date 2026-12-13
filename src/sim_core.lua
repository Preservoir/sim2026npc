-- sim2026npc/src/sim_core.lua

local S = sim2026npc
local mob_core = x_mob_core
if not mob_core then error("[sim2026npc] x_mob_core не загружен.") end

local function deep_copy(t)
    if type(t) ~= "table" then return t end
    local copy = {}
    for k, v in pairs(t) do copy[k] = deep_copy(v) end
    return copy
end

-- СПИСОК ДОСТУПНЫХ ДЕЙСТВИЙ (нативные треки из character.glb)
-- Мы экспортируем его, чтобы formspec.lua мог его прочитать.
S.actions = {
    "idle",
    "walk",
    "sprint",
    "mine",
    "sit",
    "lay"
}

local BASE_DEF = {
    initial_properties = {
        physical             = true,
        collide_with_objects = false,
        collisionbox         = { -0.3, 0.0, -0.3, 0.3, 1.7, 0.3 },
        selectionbox         = { -0.35, 0.0, -0.35, 0.35, 1.8, 0.35 },
        visual               = "mesh",
        mesh                 = "character.glb",
        textures             = { "character.png" },
        visual_size          = { x = 1, y = 1 },
        stepheight           = 1.1,
        hp_max               = 10,
        nametag_color        = "#ffffff",
        static_save          = true,
    },

    factions             = {},
    armor_groups         = { immortal = 1 },
    aggro_radius         = 0,
    melee                = nil,
    damage_effect        = { type = "none" },
    
    walk_speed           = 2.0,
    wander_speed         = 0,
    wander_radius        = 0,
    
    can_swim             = true,
    can_climb            = true,
    can_crawl            = true,
    can_open_doors       = true,
    
    -- Прямое сопоставление: имя действия = имя трека
    animations = {
        idle = "idle",
        walk = "walk",
        sprint  = "sprint",
        mine = "mine",
        sit  = "sit",
        lay  = "lay",
    },

    on_rightclick = function(self, clicker)
        local item = clicker:get_wielded_item()
        if item and item:get_name() == "sim2026npc:sim_scepter" then
            if sim2026npc.formspec and sim2026npc.formspec.show_menu then
                sim2026npc.formspec.show_menu(clicker, self)
            else
                core.chat_send_player(clicker:get_player_name(), "[sim2026npc] Формспек не загружен.")
            end
        end
    end,
}

-- Генерируем состояния на основе нашего списка S.actions
local function make_custom_states(mob_type)
    local states = {}
    for _, action in ipairs(S.actions) do
        states[action] = {
            enter = function(self)
                mob_core.halt_horizontal_velocity(self)
                -- Вызываем анимацию по её прямому имени
                mob_core.play_animation(self.object, action)
            end,
            step = function(self, dtime)
                -- Держим NPC на месте, чтобы он не "маршировал" сам по себе
                mob_core.halt_horizontal_velocity(self)
                if mob_type == "sprite" then S.sprite.update(self) end
                return action
            end,
            exit = function(self) end,
        }
    end
    return states
end

-- Регистрация 3D-NPC
local def_3d = deep_copy(BASE_DEF)
def_3d.custom_states = make_custom_states("3d")
mob_core.register_mob("sim2026npc:npc_3d", def_3d)

-- Регистрация спрайтового NPC
local def_sprite = deep_copy(BASE_DEF)
def_sprite.initial_properties.textures = { "blank.png" }
def_sprite.initial_properties.visual_size = { x = 1, y = 1 }
def_sprite.custom_states = make_custom_states("sprite")
mob_core.register_mob("sim2026npc:npc_sprite", def_sprite)

-- Хук для инициализации и синхронизации
mob_core.register_step_hook("sim2026npc:logic_hook", 100, function(self, dtime, def, moveresult)
    if self.name == "sim2026npc:npc_sprite" and self.sprite_entity then
        S.sprite.update(self)
    end

    -- Однократная инициализация при спавне
    if not self._sim_initialized then
        self._sim_initialized = true
        local record = S.registry.get(self.id)
        if record and record.name then
            self.object:set_properties({
                nametag = record.name,
                nametag_color = "#ffffff"
            })
        end
        -- По умолчанию ставим в "idle"
        self.state = "idle"
    end

    -- Если x_mob_core пытается включить "wander" или сбросить состояние, возвращаем "idle"
    if not self.state or self.state == "" or self.state == "wander" then
        self.state = "idle"
    end
end)

-- Удаление NPC
function S.despawn_entity(self)
    if not self or not self.object then return end
    if self.id then
        S.registry.by_id[self.id] = nil
        S.registry.save()
    end
    if self.sprite_entity then S.sprite.detach(self) end
    self.object:remove()
end

-- Команда очистки
core.register_chatcommand("sim2026npc_despawnall", {
    params = "", description = "Удалить всех NPC sim2026npc", privs = { server = true },
    func = function(name)
        local count = 0
        S.registry.by_id = {}
        S.registry.save()
        for _, obj in pairs(core.luaentities) do
            if obj.name == "sim2026npc:npc_3d" or obj.name == "sim2026npc:npc_sprite" then
                if obj.sprite_entity then S.sprite.detach(obj) end
                obj.object:remove()
                count = count + 1
            end
        end
        return true, ("Удалено NPC: %d. Реестр очищен."):format(count)
    end
})
