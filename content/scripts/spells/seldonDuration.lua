-- Forge: preserve ordinary Anti-Magic and double duration only for Seldon.
local Script = setmetatable({}, {__index = Base})
Script.__index = Script
function Script:convertBonuses(mechanics)
    local converted = Base.convertBonuses(self, mechanics)
    local hero = mechanics:getHeroCaster()
    if hero and hero:getHeroType():getJsonKey() == "forge:09seldon" and mechanics:getSpell():getJsonKey() == "core:antiMagic" then
        for _, b in pairs(converted) do
            if b.turns then b.turns = 2 * b.turns end
        end
    end
    return converted
end
return Script
