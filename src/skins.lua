-- sim2026npc/src/skins.lua
-- Управление 3D-скинами NPC.
-- Список скинов сканируется из textures/ по маске "npc_*.png".

local S = sim2026npc

S.skins = {}

local SKIN_PREFIX = "npc_"
local SKIN_SUFFIX = ".png"

-- Кэш списка: сканирование один раз за сессию.
local _list_cache = nil

function S.skins.get_list()
    if _list_cache then return _list_cache end

    local path = core.get_modpath("sim2026npc") .. "/textures"
    local files = core.get_dir_list(path, false) or {}

    local list = {}
    for _, fname in ipairs(files) do
        if fname:sub(1, #SKIN_PREFIX) == SKIN_PREFIX
            and fname:sub(-#SKIN_SUFFIX) == SKIN_SUFFIX then
            list[#list + 1] = fname
        end
    end
    table.sort(list)

    _list_cache = list
    return list
end

-- Сброс кэша (на случай добавления файлов без перезапуска)
function S.skins.refresh()
    _list_cache = nil
    return S.skins.get_list()
end

-- Список ВСЕХ файлов из textures/ (без маски). Для спрайтовых NPC —
-- «что нарисовано, то и скин» (можно примерить любую текстуру).
local _all_list_cache = nil

function S.skins.get_all_list()
    if _all_list_cache then return _all_list_cache end
    local path = core.get_modpath("sim2026npc") .. "/textures"
    local files = core.get_dir_list(path, false) or {}
    local list = {}
    for _, fname in ipairs(files) do
        list[#list + 1] = fname
    end
    table.sort(list)
    _all_list_cache = list
    return list
end

-- Дефолтный скин (имя файла в textures/)
S.skins.default = "npc_character.png"

function S.skins.apply(entity, skin_name)
    if not entity or not entity.object then return end
    if not skin_name or skin_name == "" then
        skin_name = S.skins.default
    end
    entity.object:set_properties({
        textures = { skin_name },
    })
end