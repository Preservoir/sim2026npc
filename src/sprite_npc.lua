-- sim2026npc/src/sprite_npc.lua
-- Управление визуалом спрайтовых NPC.
-- Создаёт сущность-двойника (upright_sprite) без физики,
-- которая каждый тик позиционируется по родителю со смещением.

sim2026npc = sim2026npc or {}
sim2026npc.sprite = {}

-- Смещение центра спрайта над точкой ног NPC для дефолтного размера (1.0).
-- half_h = 0.5 (половина от 1×1). Актуальное смещение пересчитывается
-- в sim2026npc.sprite.update из visual_size.y / 2.
local SPRITE_Y_OFFSET = 0.5

-- Регистрация сущности-двойника. Физики нет.
core.register_entity("sim2026npc:npc_sprite_visual", {
	initial_properties = {
		physical             = false,
		collide_with_objects = false,
		pointable            = false,
		visual               = "upright_sprite",
		textures             = { "blank.png" },
		visual_size          = { x = 1, y = 1 },
		static_save          = false,
	},
})

-- Удалить двойник, если он есть
function sim2026npc.sprite.detach(self)
	if self.sprite_entity then
		self.sprite_entity:remove()
		self.sprite_entity = nil
	end
end

-- Применить спрайт к NPC.
-- self — сущность NPC. skin — имя файла текстуры (например, "sim_guy1.png").
function sim2026npc.sprite.apply(self, skin)
	-- Сначала всегда чистим старый двойник
	sim2026npc.sprite.detach(self)

	-- Прячем 3D-модель (blank.png делает её невидимой,
	-- но коллизии и физика остаются на месте)
	self.object:set_properties({
		visual      = "mesh",
		mesh        = "character.b3d",
		textures    = { "blank.png" },
		visual_size = { x = 1, y = 1 },
	})

	-- Создаём двойник со смещением по Y
	local pos = self.object:get_pos()
	local sprite = core.add_entity(
		vector.new(pos.x, pos.y + SPRITE_Y_OFFSET, pos.z),
		"sim2026npc:npc_sprite_visual")
	if sprite then
		sprite:set_properties({ textures = { skin } })
		self.sprite_entity = sprite
	end
end

-- Обновить позицию двойника по родителю.
-- Смещение = 50% фактической visual_size.y → ноги на полу при любом размере.
function sim2026npc.sprite.update(self)
	if not self.sprite_entity then return end
	local p = self.object:get_pos()
	if not p then return end
	local props = self.sprite_entity:get_properties()
	local half_h = ((props and props.visual_size and props.visual_size.y) or 1.0) / 2
	self.sprite_entity:set_pos(vector.new(p.x, p.y + half_h, p.z))
end