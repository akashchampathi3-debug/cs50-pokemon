--[[
    CS50 2D
    Pokemon

    Author: Colton Ogden
    cogden@cs50.harvard.edu
]]

BattleMenuState = Class{__includes = BaseState}

function BattleMenuState:init(battleState)
    self.battleState = battleState
    local opponent = self.battleState.opponent.party.pokemon[1]
    local canCatch = opponent.currentHP <= opponent.HP * 0.25

    self.battleMenu = Menu {
        x = VIRTUAL_WIDTH - 96,
        y = VIRTUAL_HEIGHT - 64,
        width = 96,
        height = 64,
        items = {
            {
                text = 'Fight',
                onSelect = function()
                    gStateStack:pop()
                    gStateStack:push(TakeTurnState(self.battleState))
                end
            },
            {
                text = canCatch and 'Catch' or 'Catch [Locked]',
                onSelect = function()
                    if #self.battleState.player.party.pokemon >= 6 then
                        gStateStack:pop()
                        gStateStack:push(BattleMessageState('Your party is already full (6/6)!',
                        function()
                            gStateStack:push(BattleMenuState(self.battleState))
                        end))
                    elseif not canCatch then
                        gStateStack:pop()
                        gStateStack:push(BattleMessageState('Cannot catch yet! Reduce enemy HP to 25% or less.',
                        function()
                            gStateStack:push(BattleMenuState(self.battleState))
                        end))
                    else
                        gStateStack:pop()
                        gStateStack:push(TakeTurnState(self.battleState), {action = 'catch'})
                    end
                end
            },
            {
                text = 'Run',
                onSelect = function()
                    gSounds['run']:play()
                    
                    -- pop battle menu
                    gStateStack:pop()

                    -- show a message saying they successfully ran, then fade in
                    -- and out back to the field
                    gStateStack:push(BattleMessageState('You fled successfully!',
                        function() end), false)
                    Timer.after(0.5, function()
                        gStateStack:push(FadeInState({
                            r = 1, g = 1, b = 1
                        }, 1,
                        
                        -- pop message and battle state and add a fade to blend in the field
                        function()

                            -- resume field music
                            gSounds['battle-music']:stop()
                            gSounds['field-music']:play()

                            -- pop message state
                            gStateStack:pop()

                            -- pop battle state
                            gStateStack:pop()

                            gStateStack:push(FadeOutState({
                                r = 1, g = 1, b = 1
                            }, 1, function()
                                -- do nothing after fade out ends
                            end))
                        end))
                    end)
                end
            }
        }
    }
end

function BattleMenuState:update(dt)
    self.battleMenu:update(dt)
end

function BattleMenuState:render()
    self.battleMenu:render()
end--[[
    CS50 2D
    Pokemon

    Author: Colton Ogden
    cogden@cs50.harvard.edu
]]

BattleMenuState = Class{__includes = BaseState}

function BattleMenuState:init(battleState)
    self.battleState = battleState
    local opponent = self.battleState.opponent.party.pokemon[1]
    local canCatch = opponent.currentHP <= opponent.HP * 0.25

    self.battleMenu = Menu {
        x = VIRTUAL_WIDTH - 96,
        y = VIRTUAL_HEIGHT - 64,
        width = 96,
        height = 64,
        items = {
            {
                text = 'Fight',
                onSelect = function()
                    gStateStack:pop()
                    gStateStack:push(TakeTurnState(self.battleState))
                end
            },
            {
                text = 'Catch',
                onSelect = function()
                    if #self.battleState.player.party.pokemon >= 6 then
                        gStateStack:pop()
                        gStateStack:push(BattleMessageState('Your party is already full (6/6)!',
                        function()
                            gStateStack:push(BattleMenuState(self.battleState))
                        end))
                    elseif not canCatch then
                        gStateStack:pop()
                        gStateStack:push(BattleMessageState('Cannot catch yet! Reduce enemy HP to 25% or less.',
                        function()
                            gStateStack:push(BattleMenuState(self.battleState))
                        end))
                    else
                        gStateStack:pop()
                        gStateStack:push(TakeTurnState(self.battleState), {action = 'catch'})
                    end
                end
            },
            {
                text = 'Run',
                onSelect = function()
                    gSounds['run']:play()
                    
                    -- pop battle menu
                    gStateStack:pop()

                    -- show a message saying they successfully ran, then fade in
                    -- and out back to the field
                    gStateStack:push(BattleMessageState('You fled successfully!',
                        function() end), false)
                    Timer.after(0.5, function()
                        gStateStack:push(FadeInState({
                            r = 1, g = 1, b = 1
                        }, 1,
                        
                        -- pop message and battle state and add a fade to blend in the field
                        function()

                            -- resume field music
                            gSounds['battle-music']:stop()
                            gSounds['field-music']:play()

                            -- pop message state
                            gStateStack:pop()

                            -- pop battle state
                            gStateStack:pop()

                            gStateStack:push(FadeOutState({
                                r = 1, g = 1, b = 1
                            }, 1, function()
                                -- do nothing after fade out ends
                            end))
                        end))
                    end)
                end
            }
        }
    }
end

function BattleMenuState:update(dt)
    self.battleMenu:update(dt)
end

function BattleMenuState:render()
    self.battleMenu:render()
end