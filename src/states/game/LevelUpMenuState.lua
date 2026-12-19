--[[
    CS50 2D
    Pokemon
]]

LevelUpMenuState = Class{__includes = BaseState}

function LevelUpMenuState:init(items)
    self.menu = Menu {
        x = VIRTUAL_WIDTH - 220,
        y = VIRTUAL_HEIGHT - 168,
        width = 220,
        height = 104,
        font = gFonts['small'],
        showCursor = false,
        items = items
    }
end

function LevelUpMenuState:update(dt)
    self.menu:update(dt)
end

function LevelUpMenuState:render()
    self.menu:render()
end