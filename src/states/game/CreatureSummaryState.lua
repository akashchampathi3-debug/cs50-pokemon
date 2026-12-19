--[[
    CS50 2D
    Pokemon
]]

CreatureSummaryState = Class{__includes = BaseState}

function CreatureSummaryState:init(party)
    self.party = party
    self.currentIndex = 1

    self.panel = Panel(16, 16, VIRTUAL_WIDTH - 32, VIRTUAL_HEIGHT - 32)
end

function CreatureSummaryState:update(dt)
    if love.keyboard.wasPressed('left') then
        if self.currentIndex > 1 then
            self.currentIndex = self.currentIndex - 1
        else
            self.currentIndex = #self.party.pokemon
        end
        gSounds['blip']:stop()
        gSounds['blip']:play()
    elseif love.keyboard.wasPressed('right') then
        if self.currentIndex < #self.party.pokemon then
            self.currentIndex = self.currentIndex + 1
        else
            self.currentIndex = 1
        end
        gSounds['blip']:stop()
        gSounds['blip']:play()
    elseif love.keyboard.wasPressed('m') or love.keyboard.wasPressed('escape')
        or love.keyboard.wasPressed('return') or love.keyboard.wasPressed('enter') then
        gSounds['blip']:stop()
        gSounds['blip']:play()
        gStateStack:pop()
    end
end

function CreatureSummaryState:render()
    self.panel:render()

    local pokemon = self.party.pokemon[self.currentIndex]
    local total = #self.party.pokemon

    -- Header: Title and Party Index Label
    love.graphics.setFont(gFonts['medium'])
    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.print('PARTY SUMMARY', 32, 28)
    love.graphics.printf('Creature ' .. self.currentIndex .. ' / ' .. total, 32, 28, VIRTUAL_WIDTH - 64, 'right')

    -- Circular party indicators (slots 1 to 6)
    for i = 1, 6 do
        local circleX = VIRTUAL_WIDTH / 2 - 45 + (i - 1) * 18
        local circleY = 50
        if i <= total then
            if i == self.currentIndex then
                love.graphics.setColor(40/255, 120/255, 220/255, 1)
                love.graphics.circle('fill', circleX, circleY, 5)
            else
                love.graphics.setColor(100/255, 100/255, 100/255, 1)
                love.graphics.circle('fill', circleX, circleY, 4)
            end
        else
            love.graphics.setColor(180/255, 180/255, 180/255, 1)
            love.graphics.circle('line', circleX, circleY, 4)
        end
    end

    -- Left Column: Front Sprite, Name & Level
    love.graphics.setColor(1, 1, 1, 1)
    local sprite = gTextures[pokemon.battleSpriteFront]
    love.graphics.draw(sprite, 54, 72)

    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.setFont(gFonts['medium'])
    love.graphics.printf(pokemon.name, 28, 144, 120, 'center')

    love.graphics.setFont(gFonts['small'])
    love.graphics.printf('Level ' .. pokemon.level, 28, 164, 120, 'center')

    -- Right Column: Stats Breakdown
    local statX = 175
    local startY = 72
    local lineGap = 18

    love.graphics.setFont(gFonts['small'])
    love.graphics.print('HP:      ' .. pokemon.currentHP .. ' / ' .. pokemon.HP, statX, startY)
    love.graphics.print('Attack:  ' .. pokemon.attack, statX, startY + lineGap)
    love.graphics.print('Defense: ' .. pokemon.defense, statX, startY + lineGap * 2)
    love.graphics.print('Speed:   ' .. pokemon.speed, statX, startY + lineGap * 3)
    love.graphics.print('EXP:     ' .. pokemon.currentExp .. ' / ' .. pokemon.expToLevel, statX, startY + lineGap * 4)

    -- Footer Instructions
    love.graphics.setColor(90/255, 90/255, 90/255, 1)
    love.graphics.printf('< Left / Right: Switch >    [M / ESC: Close]', 32, VIRTUAL_HEIGHT - 34, VIRTUAL_WIDTH - 64, 'center')

    -- Reset color
    love.graphics.setColor(1, 1, 1, 1)
end