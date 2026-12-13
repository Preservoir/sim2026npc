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
    wander_speed         = 0,    -- Отключаем блуждание!
    wander_radius        = 0,
    
    can_swim             = true,
    can_climb            = true,
    can_crawl            = true,
    can_open_doors       = true,
    
    animations = {
        -- Исправлены названия треков: idle, walk, mine (без stand)
        idle      = { track = "idle",      speed = 1.0, loop = true },
        walk      = { track = "walk",      speed = 1.0, loop = true },
        mine      = { track = "mine",      speed = 1.0, loop = true },
        walk_mine = { track = "walk_mine", speed = 1.0, loop = true },
        sprint    = { track = "sprint",    speed = 1.0, loop = true },
    },
	-- ДОБАВЛЯЕМ ХУК АКТИВАЦИИ (он выполнится ДО x_mob_core)
     on_activate = function(self, staticdata, dtime_s)
        local data = staticdata
        if type(staticdata) == "string" and staticdata ~= "" then
            data = core.parse_json(staticdata)
        end
        if type(data) == "table" and data.id then
            self.id = data.id
        end
    end,

    -- ДОБАВЛЯЕМ ШТАТНЫЙ КОЛЛБЭК x_mob_core ДЛЯ ПРАВОГО КЛИКА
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

local function make_custom_states(mob_type)
    local states = {}
    states.stand = {
        enter = function(self)
            mob_core.halt_horizontal_velocity(self)
            mob_core.play_animation(self.object, "idle")
        end,
        step = function(self, dtime)
            if mob_type == "sprite" then S.sprite.update(self) end
            return "stand"
        end,
        exit = function(self) mob_core.stop_animation(self.object, "idle") end,
    }
    states.sleep = {
        enter = function(self)
            mob_core.halt_horizontal_velocity(self)
            mob_core.play_animation(self.object, "idle")
        end,
        step = function(self, dtime)
            if mob_type == "sprite" then S.sprite.update(self) end
            return "sleep"
        end,
        exit = function(self) mob_core.stop_animation(self.object, "idle") end,
    }
    states.work = {
        enter = function(self)
            mob_core.halt_horizontal_velocity(self)
            mob_core.play_animation(self.object, "mine")
        end,
        step = function(self, dtime)
            if mob_type == "sprite" then S.sprite.update(self) end
            return "work"
        end,
        exit = function(self) mob_core.stop_animation(self.object, "mine") end,
    }
    return states
end

-- НОВОЕ: Слушатель события on_mob_spawn от x_mob_core для установки неймтега
mob_core.listen("on_mob_spawn", function(self)
    local record = sim2026npc.registry.get(self.id)
    if record and record.name then
        self.object:set_properties({
            nametag = record.name,
            nametag_color = "#ffffff"
        })
    end
end)

local def_3d = deep_copy(BASE_DEF)
def_3d.custom_states = make_custom_states("3d")
mob_core.register_mob("sim2026npc:npc_3d", def_3d)

local def_sprite = deep_copy(BASE_DEF)
def_sprite.initial_properties.textures = { "blank.png" }
def_sprite.initial_properties.visual_size = { x = 1, y = 1 }
def_sprite.custom_states = make_custom_states("sprite")
mob_core.register_mob("sim2026npc:npc_sprite", def_sprite)

-- Подписка на событие появления моба (штатный Event Bus x_mob_core)
mob_core.listen("on_mob_spawn", function(self)
    -- Устанавливаем неймтег из нашего реестра
    local record = S.registry.get(self.id)
    if record and record.name then
        self.object:set_nametag_attributes({ text = record.name, color = "#ffffff" })
    end
    
    -- ШТАТНЫЙ перевод в состояние "stand"
    -- x_mob_core использует поле self.state для управления анимациями
    self.state = "stand"
    if self.custom_states and self.custom_states.stand then
        self.custom_states.stand.enter(self)
    end
end)

-- Хук для синхронизации спрайта (это визуальная часть, не физика)
mob_core.register_step_hook("sim2026npc:sprite_follow", 100, function(self, dtime, def, moveresult)
    if self.name == "sim2026npc:npc_sprite" and self.sprite_entity then
        S.sprite.update(self)
    end
end)

function S.despawn_entity(self)
    if not self or not self.object then return end
    if self.id then
        S.registry.by_id[self.id] = nil
        S.registry.save()
    end
    if self.sprite_entity then S.sprite.detach(self) end
    self.object:remove()
end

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