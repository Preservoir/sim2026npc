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
    pursuit_speed        = 2.0,
    attack_range         = 0.1,
    wander_speed         = 0,
    wander_radius        = 0,

    can_swim             = true,
    can_climb            = false,
    can_crawl            = false,
    can_open_doors       = true,

    animations = {
        idle   = "idle",
        walk   = "walk",
        sprint = "sprint",
        mine   = "mine",
        sit    = "sit",
        lay    = "lay",
    },

    on_rightclick = function(self, clicker)
        local item = clicker:get_wielded_item()
        if item and item:get_name() == "sim2026npc:sim_scepter" then
            local record = S.registry.get(self.id)
            if record and record.type == "sprite" then
                sim2026npc.formspec.show_menu_sprite(clicker, self)
            elseif sim2026npc.formspec and sim2026npc.formspec.show_menu then
                sim2026npc.formspec.show_menu(clicker, self)
            else
                core.chat_send_player(clicker:get_player_name(), "[sim2026npc] Формспек не загружен.")
            end
            return true
        end
    end,

    on_activate = function(self, staticdata, dtime_s)
        local data = staticdata
        if type(staticdata) == "string" and staticdata ~= "" then
            local ok, res = pcall(core.deserialize, staticdata)
            if ok then data = res end
        end
        if type(data) == "table" then
            if data.id then self.id = data.id end
            if data.state then self.state = data.state end
        end

        core.after(0.2, function()
            if not self.object or not self.object:is_valid() then return end
            local record = S.registry.get(self.id)
            if record then
                if record.name then
                    self.object:set_properties({
                        nametag = record.name,
                        nametag_color = "#ffffff"
                    })
                end
                if record.type == "sprite" then
                    local skin = record.skin
                    if not skin or skin == "default" then
                        local all = S.skins.get_all_list()
                        skin = all[1] or "sim_guy1.png"
                    end
                    S.sprite.apply(self, skin)
                elseif record.skin and record.skin ~= "default" then
                    S.skins.apply(self, record.skin)
                end
                if record.size then
                    S.apply_size(self, record.size)
                end
			end
            if self.state and self.custom_states and self.custom_states[self.state] then
                self.custom_states[self.state].enter(self)
            end
            if self.state and self.state ~= "walk" then
                self._job_active = self.state
            end
        end)
    end,

    get_staticdata = function(self)
        return core.serialize({
            id = self.id,
            state = self.state,
        })
    end,
}

-- Генерируем состояния на основе нашего списка S.actions.
-- "walk" исключён — это встроенное состояние x_mob_core (mob_ai + nav_target_pos).
local function make_custom_states(mob_type)
    local states = {}
    for _, action in ipairs(S.actions) do
        if action ~= "walk" then
            states[action] = {
                enter = function(self)
                    mob_core.halt_horizontal_velocity(self)
                    mob_core.play_animation(self.object, action)
                end,
                step = function(self, dtime)
                    mob_core.halt_horizontal_velocity(self)
                    if mob_type == "sprite" then S.sprite.update(self) end
                    S.schedule.update(self)
                    if self.state ~= action then
                        return self.state
                    end
                    return action
                end,
                exit = function(self) end,
            }
        end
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

-- Хук для инициализации, синхронизации и проверки расписания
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
        if not self.state then
            self.state = "idle"
        end
        if self.state and self.state ~= "walk" then
            self._job_active = self.state
        end
    end

    -- Тик расписания + прибытие/таймаут
    S.schedule.update(self)

    -- Если NPC выполняет job (не движение) — штатно останавливаем
    -- последующие шаги (handle_mob_wandering и т.п.), возвращая true.
    if self._job_active and self._job_active ~= "walk" then
        return true
    end

    -- Сброс состояния "wander"/пустого в "idle", если нет активной цели и job
    if not self._job_active and not self.nav_target_pos
       and (not self.state or self.state == "" or self.state == "wander") then
        self.state = "idle"
    end
end)

-- Применить визуальный размер модели (0.5..3.0).
-- Меняет только visual_size; collisionbox/physics не трогаются.
function S.apply_size(self, size)
    if not self or not self.object then return end
    size = tonumber(size) or 1.0
    if size < 0.5 then size = 0.5 end
    if size > 3.0 then size = 3.0 end
    if self.sprite_entity then
        -- sprite NPC: квадратный visual_size {size, size} — «как есть»
        self.sprite_entity:set_properties({
            visual_size = { x = size, y = size },
        })
        -- Пересчитать позицию, чтобы ноги остались на полу
        if S.sprite and S.sprite.update then
            S.sprite.update(self)
        end
    else
        self.object:set_properties({
            visual_size = { x = size, y = size },
        })
    end
end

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