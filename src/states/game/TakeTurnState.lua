--[[
    CS50 2D
    Pokemon

    Author: Colton Ogden
    cogden@cs50.harvard.edu
]]

TakeTurnState = Class{__includes = BaseState}

function TakeTurnState:init(battleState)
    self.battleState = battleState
    self.playerPokemon = self.battleState.player.party.pokemon[1]
    self.opponentPokemon = self.battleState.opponent.party.pokemon[1]

    self.playerSprite = self.battleState.playerSprite
    self.opponentSprite = self.battleState.opponentSprite

    -- figure out which pokemon is faster, as they get to attack first
    if self.playerPokemon.speed > self.opponentPokemon.speed then
        self.firstPokemon = self.playerPokemon
        self.secondPokemon = self.opponentPokemon
        self.firstSprite = self.playerSprite
        self.secondSprite = self.opponentSprite
        self.firstBar = self.battleState.playerHealthBar
        self.secondBar = self.battleState.opponentHealthBar
    else
        self.firstPokemon = self.opponentPokemon
        self.secondPokemon = self.playerPokemon
        self.firstSprite = self.opponentSprite
        self.secondSprite = self.playerSprite
        self.firstBar = self.battleState.opponentHealthBar
        self.secondBar = self.battleState.playerHealthBar
    end
end

function TakeTurnState:enter(params)
    -- check if the player chose to catch the opponent
    if params and params.action == 'catch' then
        self:attemptCatch()
        return
    end

    self:attack(self.firstPokemon, self.secondPokemon, self.firstSprite, self.secondSprite, self.firstBar, self.secondBar,

    function()

        -- remove the message
        gStateStack:pop()

        -- check to see whether the player or enemy died
        if self:checkDeaths() then
            gStateStack:pop()
            return
        end

        self:attack(self.secondPokemon, self.firstPokemon, self.secondSprite, self.firstSprite, self.secondBar, self.firstBar,
    
        function()

            -- remove the message
            gStateStack:pop()

            -- check to see whether the player or enemy died
            if self:checkDeaths() then 
                gStateStack:pop()
                return
            end

            -- remove the last attack state from the stack
            gStateStack:pop()
            gStateStack:push(BattleMenuState(self.battleState))
        end)
    end)
end

function TakeTurnState:attemptCatch()
    -- pop TakeTurnState off stack immediately; sub-states will handle the flow
    gStateStack:pop()

    -- check if party already has max 6 creatures
    if #self.battleState.player.party.pokemon >= 6 then
        gStateStack:push(BattleMessageState('Your party is already full (max 6)!',
        function()
            gStateStack:push(BattleMenuState(self.battleState))
        end))
        return
    end

    -- check if enemy HP is <= 25% of max HP
    if self.opponentPokemon.currentHP <= self.opponentPokemon.HP * 0.25 then
        gStateStack:push(BattleMessageState('You threw a Poke Ball!', function() end, false))

        Timer.after(0.8, function()
            gSounds['powerup']:stop()
            gSounds['powerup']:play()

            -- fade out enemy sprite in-place (instead of dropping down)
            Timer.tween(1.0, {
                [self.opponentSprite] = {opacity = 0}
            })
            :finish(function()
                -- pop throwing message
                gStateStack:pop()

                -- add caught pokemon to player's party
                table.insert(self.battleState.player.party.pokemon, self.opponentPokemon)

                gSounds['battle-music']:stop()
                gSounds['victory-music']:setLooping(true)
                gSounds['victory-music']:play()

                gStateStack:push(BattleMessageState('Gotcha! ' .. self.opponentPokemon.name .. ' was caught!',
                function()
                    self:fadeOutWhite()
                end))
            end)
        end)
    else
        -- catch failed because HP > 25%; opponent gets to attack
        gStateStack:push(BattleMessageState('The wild ' .. self.opponentPokemon.name .. ' broke free! Weaken it more!',
        function()
            self:attack(self.opponentPokemon, self.playerPokemon, self.opponentSprite, self.playerSprite,
                self.battleState.opponentHealthBar, self.battleState.playerHealthBar,
            function()
                gStateStack:pop()

                if self:checkDeaths() then
                    return
                end

                gStateStack:push(BattleMenuState(self.battleState))
            end)
        end))
    end
end

function TakeTurnState:attack(attacker, defender, attackerSprite, defenderSprite, attackerkBar, defenderBar, onEnd)
    
    -- first, push a message saying who's attacking, then flash the attacker
    gStateStack:push(BattleMessageState(attacker.name .. ' attacks ' .. defender.name .. '!',
        function() end, false))

    -- pause for half a second, then play attack animation
    Timer.after(0.5, function()
        
        -- attack sound
        gSounds['powerup']:stop()
        gSounds['powerup']:play()

        -- blink the attacker sprite three times
        Timer.every(0.1, function()
            attackerSprite.blinking = not attackerSprite.blinking
        end)
        :limit(6)
        :finish(function()
            
            -- play hit sound and flash defender opacity
            gSounds['hit']:stop()
            gSounds['hit']:play()

            Timer.every(0.1, function()
                defenderSprite.opacity = defenderSprite.opacity == 64/255 and 1 or 64/255
            end)
            :limit(6)
            :finish(function()
                
                -- shrink the defender's health bar over half a second, doing at least 1 dmg
                local dmg = math.max(1, attacker.attack - defender.defense)
                
                Timer.tween(0.5, {
                    [defenderBar] = {value = math.max(0, defender.currentHP - dmg)}
                })
                :finish(function()
                    defender.currentHP = defender.currentHP - dmg
                    onEnd()
                end)
            end)
        end)
    end)
end

function TakeTurnState:checkDeaths()
    if self.playerPokemon.currentHP <= 0 then
        self:faint()
        return true
    elseif self.opponentPokemon.currentHP <= 0 then
        self:victory()
        return true
    end

    return false
end

function TakeTurnState:faint()

    -- drop player sprite down below the window
    Timer.tween(0.2, {
        [self.playerSprite] = {y = VIRTUAL_HEIGHT}
    })
    :finish(function()
        
        -- when finished, push a loss message
        gStateStack:push(BattleMessageState('You fainted!',
    
        function()

            -- fade in black
            gStateStack:push(FadeInState({
                r = 0, g = 0, b = 0
            }, 1,
            function()
                
                -- restore all party pokemon to full health
                for k, pokemon in pairs(self.battleState.player.party.pokemon) do
                    pokemon.currentHP = pokemon.HP
                end

                -- resume field music
                gSounds['battle-music']:stop()
                gSounds['field-music']:play()
                
                -- pop off the battle state and back into the field
                gStateStack:pop()
                gStateStack:push(FadeOutState({
                    r = 0, g = 0, b = 0
                }, 1, function() 
                    gStateStack:push(DialogueState('Your Pokemon has been fully restored; try again!'))
                end))
            end))
        end))
    end)
end

function TakeTurnState:victory()

    -- drop enemy sprite down below the window
    Timer.tween(0.2, {
        [self.opponentSprite] = {y = VIRTUAL_HEIGHT}
    })
    :finish(function()
        -- play victory music
        gSounds['battle-music']:stop()

        gSounds['victory-music']:setLooping(true)
        gSounds['victory-music']:play()

        -- when finished, push a victory message
        gStateStack:push(BattleMessageState('Victory!',
        
        function()

            -- sum all IVs and multiply by level to get exp amount
            local exp = (self.opponentPokemon.HPIV + self.opponentPokemon.attackIV +
                self.opponentPokemon.defenseIV + self.opponentPokemon.speedIV) * self.opponentPokemon.level

            gStateStack:push(BattleMessageState('You earned ' .. tostring(exp) .. ' experience points!',
                function() end, false))

            Timer.after(1.5, function()
                gSounds['exp']:play()

                -- animate the exp filling up
                Timer.tween(0.5, {
                    [self.battleState.playerExpBar] = {value = math.min(self.playerPokemon.currentExp + exp, self.playerPokemon.expToLevel)}
                })
                :finish(function()
                    
                    -- pop exp message off
                    gStateStack:pop()

                    self.playerPokemon.currentExp = self.playerPokemon.currentExp + exp

                    -- level up if we've gone over the needed amount
                    if self.playerPokemon.currentExp >= self.playerPokemon.expToLevel then
                        
                        gSounds['levelup']:play()

                        -- set our exp to whatever the overlap is
                        self.playerPokemon.currentExp = self.playerPokemon.currentExp - self.playerPokemon.expToLevel

                        -- store previous stats before levelUp()
                        local prevHP = self.playerPokemon.HP
                        local prevAttack = self.playerPokemon.attack
                        local prevDefense = self.playerPokemon.defense
                        local prevSpeed = self.playerPokemon.speed

                        local HPIncrease, attackIncrease, defenseIncrease, speedIncrease = self.playerPokemon:levelUp()

                        -- update health bar and exp bar to reflect new level
                        self.battleState.playerHealthBar.max = self.playerPokemon.HP
                        self.battleState.playerHealthBar.value = self.playerPokemon.currentHP
                        self.battleState.playerExpBar.max = self.playerPokemon.expToLevel
                        self.battleState.playerExpBar.value = self.playerPokemon.currentExp

                        gStateStack:push(BattleMessageState('Congratulations! Level Up!',
                        function()
                            -- push the level-up stats Menu without cursor
                            gStateStack:push(LevelUpMenuState({
                                {
                                    text = 'HP: ' .. prevHP .. ' + ' .. HPIncrease .. ' = ' .. self.playerPokemon.HP,
                                    onSelect = function()
                                        gStateStack:pop()
                                        self:fadeOutWhite()
                                    end
                                },
                                {
                                    text = 'Attack: ' .. prevAttack .. ' + ' .. attackIncrease .. ' = ' .. self.playerPokemon.attack,
                                    onSelect = function()
                                        gStateStack:pop()
                                        self:fadeOutWhite()
                                    end
                                },
                                {
                                    text = 'Defense: ' .. prevDefense .. ' + ' .. defenseIncrease .. ' = ' .. self.playerPokemon.defense,
                                    onSelect = function()
                                        gStateStack:pop()
                                        self:fadeOutWhite()
                                    end
                                },
                                {
                                    text = 'Speed: ' .. prevSpeed .. ' + ' .. speedIncrease .. ' = ' .. self.playerPokemon.speed,
                                    onSelect = function()
                                        gStateStack:pop()
                                        self:fadeOutWhite()
                                    end
                                }
                            }))
                        end))
                    else
                        self:fadeOutWhite()
                    end
                end)
            end)
        end))
    end)
end

function TakeTurnState:fadeOutWhite()
    -- fade in
    gStateStack:push(FadeInState({
        r = 1, g = 1, b = 1
    }, 1, 
    function()

        -- resume field music
        gSounds['victory-music']:stop()
        gSounds['field-music']:play()
        
        -- pop off the battle state
        gStateStack:pop()
        gStateStack:push(FadeOutState({
            r = 1, g = 1, b = 1
        }, 1, function() end))
    end))
end