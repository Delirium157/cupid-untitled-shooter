-- i want to keep some miscellaneous draw functions here
require("common")
require("scripts.button")
require("scripts.enemy_new")

-- for animation
local animationTime = 0

local time = 0
local indicatorFrame = 1

-- guns
local turretGun
local currentFrame = 1
local turretGunY, rightTurretGunX, turretGunWidth

--???
local rangeGrid

local function drawRangeGrid() -- the turret can only shoot when cursor is in this range
  love.graphics.setColor(26/255, 38/255, 79/255)
  love.graphics.line(leftPanThreshold, 0, leftPanThreshold, 600)
  love.graphics.line(rightPanThreshold, 0, rightPanThreshold, 600)
  love.graphics.line(0, upwardPanThreshold, 800, upwardPanThreshold)
  love.graphics.line(0, downwardPanThreshold, 800, downwardPanThreshold)
  love.graphics.setColor(1, 1, 1)
end

function loadDrawItems()
  turretGun = cupid.sprite("sprites/turret_gun-sheet.png")
  indicatorSprite = cupid.sprite("sprites/indicator.png")
  images.turretGun = love.graphics.newImage("sprites/turret_gun.png") -- cant figure out how to use one frame of the sprite for idle

  rangeGrid = love.graphics.newCanvas(800, 600)
  rangeGrid:renderTo(drawRangeGrid)

  turretGunWidth = images.turretGun:getWidth()
  turretGunY = (300 - images.turretGun:getHeight()/2)
  rightTurretGunX = (800 - turretGunWidth)
end

local function animateWhenTurretFired(dt)
  if playShootAnimation and currentFrame ~= 5 then
    canShoot = false
    if currentFrame ~= 2 then shooting = false end -- to prevent deleting enemies when sliding mouse over them
    animationTime = animationTime + dt
    currentFrame = math.floor(animationTime * turretGun.fps) % turretGun.frames + 1
  else
    currentFrame = 1
    playShootAnimation = false
    animationTime = 0
  end
end

local function drawGuns()
  love.graphics.draw(turretGun.image, turretGun.quads[currentFrame], 0, turretGunY)
  love.graphics.draw(turretGun.image, turretGun.quads[currentFrame], rightTurretGunX, turretGunY, 0, -1, 1, turretGunWidth)
end

function drawTitleScreen()
  love.graphics.setBlendMode("alpha")
  love.graphics.setColor(221/255, 190/255, 218/255)
  love.graphics.setFont(font)
  love.graphics.print("MAYDAY!", 250, 30)

  drawTitleScreenButtons()

  love.graphics.setColor(221/255, 190/255, 218/255, 1)
  if best ~= 0 then
    love.graphics.print("Your best score: "..tostring(best), 120, 250)
  end
end

function drawEndScreen(overlay, timeTillTextShown)
  love.graphics.setColor(1,1,1,1)
  love.graphics.draw(overlay, 0, 0, 0, 800/32, 600/32)
  love.graphics.setFont(font)
  love.graphics.setColor(0, 0, 0)
  love.graphics.print("It's Over", 250, 30)
  if timeTillTextShown <= 0 then
    love.graphics.print("Here's how you did:", 150, 100)
    love.graphics.print("Ships Destroyed: "..tostring(shipsDestroyed), 150, 160)
    love.graphics.print("Best Score: "..tostring(best), 150, 220)
  end

  drawEndScreenButtons()
end

function drawUpdate(dt)
  time = time + dt
  indicatorFrame = math.floor(time * indicatorSprite.fps) % indicatorSprite.frames + 1
  animateWhenTurretFired(dt)
end

local function drawHealth()
  love.graphics.setColor(0.3, 0.3, 0.3, 0.5)
  love.graphics.rectangle("fill", 0, 0, MAX_HEALTHBAR_WIDTH, 30)
  love.graphics.setColor(0.1, 0.2, 0.9, 0.9)
  love.graphics.rectangle("fill", 0, 0, healthBarWidth, 30)
  love.graphics.setColor(1, 1, 1, 1)
end

local function drawIndicators()
  for _, ship in ipairs(alienships) do
    if ship.indicator.visible then
      love.graphics.draw(
        indicatorSprite.image, indicatorSprite.quads[indicatorFrame],
        ship.indicator.x, ship.indicator.y,
        ship.indicator.rotation, 1, 1, indicatorSpriteWidth/2
      )
    end
  end
end

function drawMisc()
  drawGuns()
  drawHealth()
  drawIndicators()
  love.graphics.setBlendMode("alpha", "premultiplied")
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.draw(rangeGrid, 0, 0)
end
