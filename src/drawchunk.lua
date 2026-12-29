-- sim2026npc/src/drawchunk.lua
-- Визуализация границ mapblock (16x16x16) в виде каркаса из частиц.
-- Вызывается из items.lua при правом клике скипетром по ноде
-- (или по воздуху / чужой сущности).

local S = sim2026npc

S.drawchunk = {}

local CHUNK    = 16          -- размер mapblock (стандарт Luanti)
local SIZE     = 2.0         -- размер одной частицы в блоках (чтобы было видно)
local LIFETIME = 20          -- время жизни частиц, сек
local TEXTURE  = "sim_scepter.png"
local GLOW     = 14          -- максимальное свечение (0..14)

-- Определить нижний угол mapblock по позиции узла
local function block_origin(pos)
    return {
        x = math.floor(pos.x / CHUNK) * CHUNK,
        y = math.floor(pos.y / CHUNK) * CHUNK,
        z = math.floor(pos.z / CHUNK) * CHUNK,
    }
end

-- Нарисовать каркас (12 рёбер) вокруг mapblock
function S.drawchunk.show(player, center_pos)
    if not player or not center_pos then return end
    local name = player:get_player_name()
    local o = block_origin(center_pos)

    -- Одна точка каркаса
    local function emit(x, y, z)
        core.add_particle({
            pos                 = { x = x, y = y, z = z },
            velocity            = { x = 0, y = 0, z = 0 },
            acceleration        = { x = 0, y = 0, z = 0 },
            expirationtime      = LIFETIME,
            size                = SIZE,
            collisiondetection  = false,
            texture             = TEXTURE,
            playername          = name,
            glow                = GLOW,
        })
    end

    -- 4 ребра вдоль X
    for i = 0, CHUNK do
        emit(o.x + i, o.y,         o.z)
        emit(o.x + i, o.y,         o.z + CHUNK)
        emit(o.x + i, o.y + CHUNK, o.z)
        emit(o.x + i, o.y + CHUNK, o.z + CHUNK)
    end

    -- 4 ребра вдоль Y
    for i = 0, CHUNK do
        emit(o.x,         o.y + i, o.z)
        emit(o.x,         o.y + i, o.z + CHUNK)
        emit(o.x + CHUNK, o.y + i, o.z)
        emit(o.x + CHUNK, o.y + i, o.z + CHUNK)
    end

    -- 4 ребра вдоль Z
    for i = 0, CHUNK do
        emit(o.x,         o.y,         o.z + i)
        emit(o.x,         o.y + CHUNK, o.z + i)
        emit(o.x + CHUNK, o.y,         o.z + i)
        emit(o.x + CHUNK, o.y + CHUNK, o.z + i)
    end

    core.chat_send_player(name,
        ("[sim2026npc] Mapblock: X %d..%d, Y %d..%d, Z %d..%d (%d сек)"):format(
            o.x, o.x + CHUNK - 1,
            o.y, o.y + CHUNK - 1,
            o.z, o.z + CHUNK - 1,
            LIFETIME))
end