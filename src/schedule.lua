-- sim2026npc/src/schedule.lua
-- Применение расписания NPC по игровому времени.

local S = sim2026npc

S.schedule = {}

local ARRIVE_DIST = 0.3
local MOVE_TIMEOUT = 30

local function current_hour()
    local t = core.get_timeofday() or 0
    if t < 0 then t = 0 end
    if t >= 1 then t = t - math.floor(t) end
    local h = math.floor(t * 24)
    if h >= 24 then h = 0 end
    return h
end

-- Установить job (не движение) и включить его анимацию.
local function set_job(entity, job)
    if not job or job == "" then job = "idle" end
    if job == "walk" then job = "idle" end
    entity._job_active = job
    entity.state = job
    if entity.custom_states and entity.custom_states[job] then
        entity.custom_states[job].enter(entity)
    end
end

-- Применить расписание для указанного часа.
function S.schedule.apply(entity, hour)
    if not entity or not entity.id or not entity.object then return end
    local record = S.registry.get(entity.id)
    if not record then return end

    hour = hour or current_hour()
    local schedule = record.schedule or {}

    local entry, entry_idx = nil, nil
    for i, e in ipairs(schedule) do
        local t = tonumber(e.time)
        if t and t == hour then
            entry = e
            entry_idx = i
            break
        end
    end

    if not entry then
        core.log("warning", ("[sim2026npc] schedule hour=%d: no matching entry"):format(hour))
        return
    end

    local job = entry.job
    if not job or job == "" then
        core.log("warning", ("[sim2026npc] schedule hour=%d entry#%d: empty job, skip")
            :format(hour, entry_idx))
        return
    end

    local tx = tonumber(entry.x)
    local ty = tonumber(entry.y)
    local tz = tonumber(entry.z)

    if not tx or not ty or not tz then
        core.log("warning", ("[sim2026npc] schedule hour=%d entry#%d -> job=%s (no coords)")
            :format(hour, entry_idx, job))
        set_job(entity, job)
        return
    end

    local pos = entity.object:get_pos()
    if not pos then return end

    local dx = tx - pos.x
    local dz = tz - pos.z
    local dist = math.sqrt(dx * dx + dz * dz)

    if dist < ARRIVE_DIST then
        core.log("warning", ("[sim2026npc] schedule hour=%d entry#%d -> job=%s (already there)")
            :format(hour, entry_idx, job))
        set_job(entity, job)
        return
    end

    core.log("warning", ("[sim2026npc] schedule hour=%d entry#%d -> job=%s, target=(%d,%d,%d) dist=%.1f")
        :format(hour, entry_idx, job, tx, ty, tz, dist))

    -- Сбросить старую цель навигации x_mob_core
    entity.nav_target_pos = nil
    if entity.path_state then
        entity.path_state.waypoints = nil
        entity.path_state.index = 1
    end

    entity._job_on_arrive = job
    entity._job_target    = { x = tx, y = ty, z = tz }
    entity._move_start_time = core.get_gametime()
    entity._job_active    = nil

    -- Если сидел/лежал — сначала выходим в idle (сбросить «сидячий» трек)
    if entity.state == "sit" or entity.state == "lay" then
        entity.state = "idle"
        if entity.custom_states and entity.custom_states.idle then
            entity.custom_states.idle.enter(entity)
        end
    end

    -- Встроенное состояние "walk" — его обрабатывает mob_ai и pathfinding
    entity.state = "walk"
    entity.nav_target_pos = vector.new(tx, ty, tz)
end

-- Тик: отслеживает смену часа.
function S.schedule.tick(entity)
    if not entity or not entity.id then return end
    local h = current_hour()
    if entity._last_hour ~= h then
        core.log("warning", ("[sim2026npc] tick: hour %s -> %s (id=%s)"):format(
            tostring(entity._last_hour), h, tostring(entity.id)))
        entity._last_hour = h
        S.schedule.apply(entity, h)
    end
end

-- Единая точка обновления: тик + прибытие + таймаут.
function S.schedule.update(entity)
    if not entity or not entity.id then return end

    -- 1. Проверка смены часа
    S.schedule.tick(entity)

    -- 2. Прибытие / таймаут — трекаем по _job_target
    if entity._job_on_arrive and entity._job_target then
        local pos = entity.object:get_pos()
        if not pos then return end

        local target = entity._job_target
        local dx = target.x - pos.x
        local dz = target.z - pos.z
        local dist = math.sqrt(dx * dx + dz * dz)

        if dist < ARRIVE_DIST then
            local job = entity._job_on_arrive
            entity._job_on_arrive = nil
            entity._job_target     = nil
            entity.nav_target_pos  = nil
            entity._move_start_time = nil
            if entity.path_state then
                entity.path_state.waypoints = nil
                entity.path_state.index = 1
            end
            set_job(entity, job or "idle")
        else
            local now = core.get_gametime()
            if not entity._move_start_time then
                entity._move_start_time = now
            elseif now - entity._move_start_time > MOVE_TIMEOUT then
                core.log("warning", "[sim2026npc] walk: timeout 30s, giving up")
                entity._job_on_arrive = nil
                entity._job_target     = nil
                entity.nav_target_pos  = nil
                entity._move_start_time = nil
                if entity.path_state then
                    entity.path_state.waypoints = nil
                    entity.path_state.index = 1
                end
                set_job(entity, "idle")
            end
        end
    end
end

return S.schedule