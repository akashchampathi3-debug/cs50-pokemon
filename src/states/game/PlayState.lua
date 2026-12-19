--[[
    CS50 2D
    Pokemon

    Author: Colton Ogden
    cogden@cs50.harvard.edu
]]

PlayState = Class{__includes = BaseState}

function PlayState:init()
    self.level = Level()

    gSounds['field-music']:setLooping(true)
    gSounds['field-music']:play()

    self.dialogueOpened = false
end

function PlayState:update(dt)
    if not self.dialogueOpened and love.keyboard.wasPressed('p') then
        
        -- heal player pokemon
        gSounds['heal']:play()
        self.level.player.party.pokemon[1].currentHP = self.level.player.party.pokemon[1].HP
        
        -- show a dialogue for it, allowing us to do so again when closed
        gStateStack:push(DialogueState('Your Pokemon has been healed!',
    
        function()
            self.dialogueOpened = false
        end))
    end

    -- open Party Summary UI when pressing 'M' in the field
    if not self.dialogueOpened and love.keyboard.wasPressed('m') then
        gSounds['blip']:stop()
        gSounds['blip']:play()
        gStateStack:push(CreatureSummaryState(self.level.player.party))
        return
    end

    self.level:update(dt)
end

function PlayState:render()
    self.level:render()
end