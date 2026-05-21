-----------------------------------------------------------------------------------------
--
-- main.lua
--
-----------------------------------------------------------------------------------------

-- Your code here

local background = display.newImageRect( "background.png", 360, 570 )
background.x = display.contentCenterX
background.y = display.contentCenterY
 
local platform = display.newImageRect( "platform.png", 300, 50 )
platform.x = display.contentCenterX
platform.y = display.contentHeight-25
platform.myName = "platform"
 
local balloon
local pushBalloon

local physics = require( "physics" )
physics.start()

local function createBalloon()
    if balloon and balloon.removeSelf then balloon:removeSelf(); balloon = nil end
    balloon = display.newImageRect( "balloon.png", 112, 112 )
    balloon.x = display.contentCenterX
    balloon.y = display.contentCenterY
    balloon.alpha = 0.8
    physics.addBody( balloon, "dynamic", { radius=50, bounce=0.3 } )
    -- tap listener forwards to `pushBalloon` (defined later)
    balloon:addEventListener( "tap", function(e) return pushBalloon(e) end )
    -- collision listener attached here
    balloon.collision = function(self, event)
        if event.phase == "began" then
            local hitPlatform = (event.other == platform) or (event.other and event.other.myName == "platform")
            if hitPlatform and gameActive then
                gameActive = false
                transition.cancel(balloon)
                balloon:setLinearVelocity(0,0)
                balloon.angularVelocity = 0
                pcall(physics.removeBody, balloon)
                balloon.xScale = 1
                balloon.yScale = 1
                if gameOverText then display.remove(gameOverText) end
                gameOverText = display.newText({ text = "Game Over\nScore: "..score, x = display.contentCenterX, y = display.contentCenterY - 20, font = native.systemFontBold, fontSize = 26, align = "center" })
                gameOverText:setFillColor(1,0.2,0.2)
            end
        end
    end
    balloon:addEventListener( "collision" )
    return balloon
end

-- Score display
local score = 0
local scoreText = display.newText({
    text = "Score: 0",
    x = display.contentCenterX,
    y = 30,
    font = native.systemFontBold,
    fontSize = 28
})
scoreText:setFillColor(1, 1, 1)
 
physics.addBody( platform, "static" )

-- Invisible walls to keep the ball inside the screen
local wallThickness = 40
local leftWall = display.newRect( -wallThickness/2, display.contentCenterY, wallThickness, display.contentHeight*2 )
leftWall.alpha = 0.01
local rightWall = display.newRect( display.contentWidth + wallThickness/2, display.contentCenterY, wallThickness, display.contentHeight*2 )
rightWall.alpha = 0.01
local topWall = display.newRect( display.contentCenterX, -wallThickness/2, display.contentWidth*2, wallThickness )
topWall.alpha = 0.01

physics.addBody( leftWall, "static" )
physics.addBody( rightWall, "static" )
physics.addBody( topWall, "static" )

-- create initial balloon instance
createBalloon()
 
-- game active flag
local gameActive = true

pushBalloon = function( event )
    if not gameActive then
        resetGame()
        return true
    end
    -- visual feedback: small pop animation
    transition.cancel(balloon)
    transition.to(balloon, { time=80, xScale=0.9, yScale=0.9, onComplete=function()
        transition.to(balloon, { time=120, xScale=1, yScale=1 })
    end })

    -- improved touch->physics: push AWAY from the touch point
    local touchX = event.x or event.xStart or display.contentCenterX
    local touchY = event.y or event.yStart or display.contentCenterY
    local dx = balloon.x - touchX
    local dy = balloon.y - touchY
    local horizFactor = 0.018
    local vertFactor = 0.022
    local maxH = 1.6
    local maxV = 1.8
    local impulseX = dx * horizFactor
    local impulseY = dy * vertFactor
    if impulseX > maxH then impulseX = maxH elseif impulseX < -maxH then impulseX = -maxH end
    if impulseY < -maxV then impulseY = -maxV elseif impulseY > maxV then impulseY = maxV end

    -- apply physics impulse and a small angular impulse for spin
    balloon:applyLinearImpulse( impulseX, impulseY, balloon.x, balloon.y )
    balloon:applyAngularImpulse( impulseX * 0.12 )

    -- increment score and update text
    score = score + 1
    scoreText.text = "Score: " .. score

    return true
end


-- Reset button (top-left) to reset ball position and score
local function resetGame()
    -- remove existing balloon and physics body
    if balloon then
        pcall(physics.removeBody, balloon)
        if balloon.removeSelf then balloon:removeSelf(); balloon = nil end
    end
    score = 0
    scoreText.text = "Score: " .. score
    -- recreate balloon and clear game over
    createBalloon()
    gameActive = true
    if gameOverText then display.remove(gameOverText); gameOverText = nil end
end

-- Create a visible Reset button (rounded rect with label)
local resetGroup = display.newGroup()
local btnW, btnH = 90, 36
local resetBg = display.newRoundedRect( resetGroup, 50, 30, btnW, btnH, 8 )
resetBg:setFillColor(0.9, 0.1, 0.1)
resetBg.strokeWidth = 2
resetBg:setStrokeColor(0.7,0.05,0.05)
local resetLabel = display.newText( resetGroup, "Reset", 50, 30, native.systemFontBold, 18 )
resetLabel:setFillColor(1,1,1)
resetGroup.x = 0
resetGroup.y = 0

local function onResetTap()
    resetGame()
    return true
end
resetGroup:addEventListener("tap", onResetTap)