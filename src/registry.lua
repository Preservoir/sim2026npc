-- sim2026npc/src/registry.lua
-- Реестр всех NPC. Хранится в mod storage.
-- block_key = блок, где NPC создан ("домашний" блок).
-- type = "3d" или "sprite" (тип сущности).

sim2026npc = sim2026npc or {}
sim2026npc.registry = {
	by_id = {},   -- id -> { name, block_key, type, skin }
}

local R = sim2026npc.registry
local storage = core.get_mod_storage()

local FIRST_NAMES = {
	"Anna", "Boris", "Clara", "Dima", "Elena",
	"Felix", "Greta", "Igor", "Nina", "Oleg",
}

function R.block_key(pos)
	return ("%d_%d_%d"):format(
		math.floor(pos.x / 16),
		math.floor(pos.y / 16),
		math.floor(pos.z / 16)
	)
end

function R.gen_id()
	return tostring(core.get_us_time()) .. math.random(1000, 9999)
end

function R.random_name()
	return FIRST_NAMES[math.random(#FIRST_NAMES)]
end

-- Регистрация нового NPC. type = "3d" или "sprite"
function R.register(pos, name, type)
	local id = R.gen_id()
	R.by_id[id] = {
		name      = name or R.random_name(),
		block_key = R.block_key(pos),
		type      = type or "3d",
		skin      = "default",
		schedule  = {},   -- НОВОЕ: пустой массив слотов
		size      = 1.0,  -- размер модели (0.5..3.0)
	}
	R.save()
	return id
end

function R.get(id)
	return R.by_id[id]
end

function R.set_name(id, name)
	local rec = R.by_id[id]
	if not rec then return false end
	rec.name = name
	R.save()
	return true
end

function R.set_block(id, pos)
	local rec = R.by_id[id]
	if not rec then return false end
	rec.block_key = R.block_key(pos)
	R.save()
	return true
end

function R.set_skin(id, skin)
	local rec = R.by_id[id]
	if not rec then return false end
	rec.skin = skin
	R.save()
	return true
end

function R.set_schedule(id, schedule)
    local rec = R.by_id[id]
    if not rec then return false end
    rec.schedule = schedule
    R.save()
    return true
end

function R.set_size(id, size)
    local rec = R.by_id[id]
    if not rec then return false end
    rec.size = size
    R.save()
    return true
end

function R.save()
	storage:set_string("npcs", core.write_json(R.by_id))
end

function R.load()
	local raw = storage:get_string("npcs")
	if raw == "" then return end
	local data = core.parse_json(raw)
	if type(data) ~= "table" then return end
	R.by_id = data
end

R.load()