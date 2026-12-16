-- Adapted from VCMI scripts/spells/clone.lua (VCMI contributors).
-- SPDX-License-Identifier: GPL-2.0-or-later
-- QA19A3: scale cloned count by the living caster stack; preserve the core clone marker.
local Base = require("spells/unitEffect")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

function Script:isReceptive(mechanics, unit)
	
	return Base.isReceptive(self, mechanics, unit)
end

function Script:cloneCount(mechanics, unit)
    local caster = mechanics:getUnitCaster()
    if caster == nil or not caster:isAlive() or caster:isClone() then return 0 end
    if caster:unitID() == unit:unitID() then return 0 end
    local hp = unit:getCreature():getMaxHealth()
    if hp <= 0 then return 0 end
    return math.min(unit:getCount(), math.floor(caster:getCount() * self.hpPerAlien / hp))
end

function Script:isValidTarget(mechanics, unit)
    if self:cloneCount(mechanics, unit) < 1 then return false end
	if unit:isClone()  then return false end
	if unit:hasClone() then return false end
	return unit:isValidTarget(false)
end

function Script:apply(mechanics, server, target)
	local battle = mechanics:getBattle()
	for _, dest in ipairs(target) do
		local unit = dest.unit
		if unit == nil then goto continue end
		local count = self:cloneCount(mechanics, unit)
		if count < 1 then goto continue end

		local creature = unit:getCreature()
		local hex = battle:getAvailableHex(
			creature,
			mechanics:getCasterSide(),
			unit:getPosition()
		)
		if not hex:isValid() then break end

		local cloneUnit = server:addUnit(battle, {
			count    = count,
			type     = creature,
			side     = mechanics:getCasterSide(),
			position = hex,
			summoned = true
		})
		if cloneUnit == nil then break end

		local cloneState = cloneUnit:copy()
		cloneState:setCloned(true)
		server:changeUnit(battle, cloneState)

		local originalState = unit:copy()
		originalState:setClone(cloneUnit)
		server:changeUnit(battle, originalState)

		server:addUnitBonus(battle, cloneUnit, {
			duration          = ENUM.BonusDuration.nTurns,
			type              = "NONE",
			sourceType        = ENUM.BonusSource.spellEffect,
			val               = 0,
			sourceID          = "core:clone",
			sourceSecondaryID = mechanics:getEffectLevel(),
			turns             = mechanics:getEffectDuration()
		}, true)

		::continue::
	end
end

return Script
