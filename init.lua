sim2026npc = {}

-- Инициализация мода. Загрузка модулей в порядке зависимостей.

local modpath = core.get_modpath("sim2026npc")

-- 1. Реестр: база данных NPC (имена, скины, типы). Не зависит ни от чего.
dofile(modpath .. "/src/registry.lua")

-- 2. API: публичные функции для других модов (пока заготовка).
-- dofile(modpath .. "/src/api.lua")

-- 3. Спрайты: логика "двойников" для плоских NPC.
dofile(modpath .. "/src/sprite_npc.lua")

-- 4. Ядро: регистрация мобов через x_mob_core (зависит от registry и sprite_npc).
dofile(modpath .. "/src/sim_core.lua")

-- 5. Предметы: яйца спавна и скипетр.
dofile(modpath .. "/src/items.lua")

-- 6. Формспек: меню скипетра (зависит от registry и api/npc).
dofile(modpath .. "/src/formspec.lua")

-- 7. Визуализация чанка.
dofile(modpath .. "/src/drawchunk.lua")
