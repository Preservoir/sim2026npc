-- sim2026npc/src/formspec.lua
-- Две формы: "sim2026npc:menu" (3D-NPC, с расписанием) и
-- "sim2026npc:menu_sprite" (спрайт-NPC, без расписания).

local S = sim2026npc

S.formspec = {}

-- ==== Константы 3D-меню ====
local SCHEDULE_ROWS  = 12
local ROW_HEIGHT     = 0.5
local ROW_START_Y    = 1.35
local FIELD_Y_OFFSET = 0.45
local NPC_SCHEDULE_Y = 0.55
local SIZE_ROW_Y     = 2.4

-- ==== Общие helpers ====

local function apply_name(player, lua_entity, id, record, raw_name)
    if not raw_name or raw_name == "" then return end
    local new_name = raw_name
    local bad = false
    if new_name:sub(1, 1) == "/" then bad = true end
    if new_name:find("fuck", 1, true) then bad = true end
    if new_name:find("Fuck", 1, true) then bad = true end
	-- Запрет символов, ломающих formspec-инъекцию в field[...;name;;...]:
    --   [ ] ; , — разделители и скобки формспека
    --   \n \r    — переводы строк (ломают формат)
    if new_name:find("[%[%];,%c]") then bad = true end
    if bad then
        new_name = S.registry.random_name()
        core.chat_send_player(player:get_player_name(),
            ("[sim2026npc] Недопустимое имя. Заменено на '%s'."):format(new_name))
    end
    if new_name ~= record.name then
        S.registry.set_name(id, new_name)
        lua_entity.object:set_properties({
            nametag = new_name,
            nametag_color = "#ffffff"
        })
    end
end

local function apply_skin(lua_entity, id, record, skin_name)
    if not skin_name then return end
    S.registry.set_skin(id, skin_name)
    if record.type == "sprite" then
        S.sprite.apply(lua_entity, skin_name)
    else
        S.skins.apply(lua_entity, skin_name)
    end
end

local function apply_size(lua_entity, id, record, raw_size)
    local size_val = tonumber(raw_size)
    if not size_val then size_val = 1.0 end
    if size_val < 0.5 then size_val = 0.5 end
    if size_val > 3.0 then size_val = 3.0 end
    size_val = math.floor(size_val * 100 + 0.5) / 100
    S.registry.set_size(id, size_val)
    if S.apply_size then
        S.apply_size(lua_entity, size_val)
    end
end

-- ==== Меню 3D-NPC (с расписанием) ====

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

    local skin_list = S.skins.get_list()
    local skin_idx = 1
    if record.skin then
        for i, s in ipairs(skin_list) do
            if s == record.skin then skin_idx = i; break end
        end
    end

    local fs = "size[16,11]"

    fs = fs .. "box[0,0;8,11;#A8C8E8]"
    fs = fs .. "box[8,0;8,11;#B8D8B0]"

    -- Row 1: ID по правому краю левой половины
    local id_text = ("NPC: %s"):format(lua_entity.id)
    local id_x = 8 - (#id_text * 0.14)
    if id_x < 0.3 then id_x = 0.3 end
    fs = fs .. ("label[%.1f,0.15;%s]"):format(id_x, id_text)

    -- Row 2: NPC Schedule по центру левой половины
    local sched_text = "NPC Schedule"
    local sched_x = 4.0 - (#sched_text * 0.14) / 2
    fs = fs .. ("label[%.1f,%.1f;%s]"):format(sched_x, NPC_SCHEDULE_Y, sched_text)

    -- Row 3: заголовки
    fs = fs .. "label[0.3,0.95;Job]"
    fs = fs .. "label[3.5,0.95;Starts at]"
    fs = fs .. "label[5.1,0.95;x]"
    fs = fs .. "label[6.5,0.95;y]"
    fs = fs .. "label[7.9,0.95;z]"

    -- Row 4+: расписание
    local jobs_csv = table.concat(S.actions, ",")
    local schedule = record.schedule or {}
    for i = 1, SCHEDULE_ROWS do
        local entry   = schedule[i] or {}
        local job     = entry.job or ""
        local time    = entry.time or ""
        local cx      = entry.x or ""
        local cy      = entry.y or ""
        local cz      = entry.z or ""
        local job_idx = 1
        for j, a in ipairs(S.actions) do
            if a == job then job_idx = j; break end
        end
        local row_y = ROW_START_Y + (i - 1) * ROW_HEIGHT
        local y_field = row_y + FIELD_Y_OFFSET
        fs = fs .. ("dropdown[0.3,%.1f;3.4,0.5;job%02d;%s;%d]"):format(row_y, i, jobs_csv, job_idx)
        fs = fs .. ("field[4.0,%.1f;0.8,0.5;time%02d;;%s]"):format(y_field, i, time)
        fs = fs .. ("field[5.1,%.1f;1.2,0.5;x%02d;;%s]"):format(y_field, i, cx)
        fs = fs .. ("field[6.5,%.1f;1.2,0.5;y%02d;;%s]"):format(y_field, i, cy)
        fs = fs .. ("field[7.9,%.1f;1.2,0.5;z%02d;;%s]"):format(y_field, i, cz)
    end

    -- Правая половина: Name, Skin, Size, Save
    fs = fs .. "label[10.3,0.45;Name]"
    fs = fs .. ("field[12.0,0.7;4.0,0.7;name;;%s]"):format(record.name or "")

    fs = fs .. "label[10.3,1.45;Skin]"
    fs = fs .. ("dropdown[12.0,1.3;4.0,0.7;skin;%s;%d]"):format(
        table.concat(skin_list, ","), skin_idx)

    local size_val = record.size or 1.0
    fs = fs .. ("label[10.3,%.1f;Size]"):format(SIZE_ROW_Y)
    fs = fs .. ("field[12.0,%.1f;0.8,0.7;size;;%s]"):format(SIZE_ROW_Y + 0.05, tostring(size_val))

    fs = fs .. "button[12.0,10.0;4.0,0.8;save;Save changes]"

    player:get_meta():set_string("sim2026npc_menu_id", lua_entity.id)
    core.show_formspec(player:get_player_name(), "sim2026npc:menu", fs)
end

-- ==== Меню спрайт-NPC (без расписания) ====

function S.formspec.show_menu_sprite(player, lua_entity)
    if not lua_entity.id then
        core.chat_send_player(player:get_player_name(), "[sim2026npc] Ошибка: у NPC нет ID.")
        return
    end

    local record = S.registry.get(lua_entity.id)
    if not record then
        core.chat_send_player(player:get_player_name(), "[sim2026npc] Ошибка: NPC не найден в реестре.")
        return
    end

    -- Все файлы из textures/ (без маски) — примеряем любую текстуру
    local skin_list = S.skins.get_all_list()
    local skin_idx = 1
    if record.skin then
        for i, s in ipairs(skin_list) do
            if s == record.skin then skin_idx = i; break end
        end
    end

    local fs = "size[16,11]"

    -- Левая половина нейтральная (пустая), правая — как у 3D-меню
    fs = fs .. "box[0,0;8,11;#7F7F7F]"
    fs = fs .. "box[8,0;8,11;#B8D8B0]"

    -- Правая половина: Name, Skin, Size, Save (те же координаты, что в 3D-меню)
    fs = fs .. "label[10.3,0.45;Name]"
    fs = fs .. ("field[12.0,0.7;4.0,0.7;name;;%s]"):format(record.name or "")

    fs = fs .. "label[10.3,1.45;Skin]"
    fs = fs .. ("dropdown[12.0,1.3;4.0,0.7;skin;%s;%d]"):format(
        table.concat(skin_list, ","), skin_idx)

    local size_val = record.size or 1.0
    fs = fs .. ("label[10.3,%.1f;Size]"):format(SIZE_ROW_Y)
    fs = fs .. ("field[12.0,%.1f;0.8,0.7;size;;%s]"):format(SIZE_ROW_Y + 0.05, tostring(size_val))

    fs = fs .. "button[12.0,10.0;4.0,0.8;save;Save changes]"

    player:get_meta():set_string("sim2026npc_menu_id", lua_entity.id)
    core.show_formspec(player:get_player_name(), "sim2026npc:menu_sprite", fs)
end

-- ==== Единый обработчик ====

core.register_on_player_receive_fields(function(player, formname, fields)
    if formname ~= "sim2026npc:menu" and formname ~= "sim2026npc:menu_sprite" then
        return false
    end

    if not fields.save then return true end

    local is_sprite_menu = (formname == "sim2026npc:menu_sprite")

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

    local record = S.registry.get(id)
    if not record then return true end

    -- 1. Name
    if fields.name then
        apply_name(player, lua_entity, id, record, fields.name)
    end

    -- 2. Skin
    if fields.skin then
        apply_skin(lua_entity, id, record, fields.skin)
    end

    -- 3. Size
    if fields.size ~= nil then
        apply_size(lua_entity, id, record, fields.size)
    end

    -- 4. Schedule (только для 3D-меню; спрайт-NPC расписание не играет)
    if not is_sprite_menu then
        local schedule = {}
        local pos = lua_entity.object:get_pos() or { x = 0, y = 0, z = 0 }
        local last_time = nil

        for i = 1, SCHEDULE_ROWS do
            local sfx      = string.format("%02d", i)
            local job      = fields["job"  .. sfx] or ""
            local time_raw = fields["time" .. sfx] or ""

            if time_raw == "" then
                schedule[i] = { job = "", time = "", x = "", y = "", z = "" }
            else
                local t = tonumber(time_raw)
                local valid = (t ~= nil)
                    and (t == math.floor(t))
                    and (t >= 0) and (t <= 23)

                if valid and last_time ~= nil and t <= last_time then
                    valid = false
                end

                if not valid then
                    if last_time == nil then
                        t = 1
                    else
                        t = last_time + 1
                    end
                    if t > 23 then
                        t = 23
                        core.log("warning",
                            "[sim2026npc] schedule: время превысило 23, установлено 23")
                    end
                end

                last_time = t
                local time_str = tostring(t)

                local function coord_val(name)
                    local s = fields[name .. sfx] or ""
                    local v = tonumber(s)
                    if not v or v ~= math.floor(v)
                       or v < -29000 or v > 29000 then
                        v = math.floor(pos[name] or 0)
                    end
                    return tostring(v)
                end

                schedule[i] = {
                    job  = job,
                    time = time_str,
                    x    = coord_val("x"),
                    y    = coord_val("y"),
                    z    = coord_val("z"),
                }
            end
        end

        S.registry.set_schedule(id, schedule)
    end

    -- Применить расписание (только для 3D)
    if not is_sprite_menu and S.schedule and S.schedule.apply then
        S.schedule.apply(lua_entity)
    end

    core.chat_send_player(player:get_player_name(),
        ("[sim2026npc] NPC %s: изменения сохранены."):format(record.name or "?"))
    return true
end)