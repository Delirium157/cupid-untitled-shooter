require("common")
require("scripts.background")
require("scripts.drawfunctions")
require("scripts.enemy_new")
require("scripts.input")

-- images
local bg
local crosshairEnabledImage, crosshairDisabledImage

--objects
local cursor

-- health and damage
local damageCooldown = 1

function love.load()
  love.graphics.setDefaultFilter("nearest", "nearest")
  loadDrawItems()
  loadEnemy()
  loadInput()
  font = love.graphics.newFont(100)

  bg = getBackgroundStars()
  crosshairEnabledImage = love.image.newImageData("sprites/crosshair_shoot.png")
  crosshairDisabledImage = love.image.newImageData("sprites/crosshair_noShoot.png")

  crosshairEnabled = love.mouse.newCursor(crosshairEnabledImage, 15, 15)
  crosshairDisabled = love.mouse.newCursor(crosshairDisabledImage, 15, 15)

  love.mouse.setCursor(crosshairDisabled)
  love.mouse.setPosition(400, 300)
end

local function updateMovingOrigin(dt)
  MOVING_ORIGIN.x = MOVING_ORIGIN.x + (panDirection['x'] * panSpeed) * dt
  MOVING_ORIGIN.y = MOVING_ORIGIN.y + (panDirection['y'] * panSpeed) * dt
end

local function moveSpawnRange() -- move the spawning region to be relative to MOVING_ORIGIN not the top-left of screen
  spawnRange.startX = MOVING_ORIGIN.x + (-800 + leftPanThreshold)
  spawnRange.endX = MOVING_ORIGIN.x + (-CANVAS_LEFT_LIMIT - 150)
  spawnRange.startY = MOVING_ORIGIN.y + (-300 + upwardPanThreshold)
  spawnRange.endY = MOVING_ORIGIN.y + (-CANVAS_UP_LIMIT + 150)
end

local function mainloop(dt)
  moveSpawnRange()
  updateEnemy(dt)

  damageCooldown = damageCooldown - dt

  if damageThisFrame ~= 0 and damageCooldown <= 0 then
    health = health - damageThisFrame
    healthBarWidth = health/MAX_HEALTH * MAX_HEALTHBAR_WIDTH
    damageCooldown = 1
  end

  damageThisFrame = 0

  drawUpdate(dt)

  if not canShoot then love.mouse.setCursor(crosshairDisabled) else love.mouse.setCursor(crosshairEnabled) end
end

function love.update(dt)
  cupid.update(dt)
  getInput(dt)

  canShoot = true
  panBackground(dt)
  updateMovingOrigin(dt)

  if gamestate == "main" then
    mainloop(dt)
  end
end

function love.draw()

  love.graphics.clear(9/255, 6/255, 25/255)
  love.graphics.setBlendMode("alpha", "premultiplied")
  love.graphics.setColor(1, 1, 1, 1) -- prevent canvas tinting
  love.graphics.draw(bg, canvas_pos[1], canvas_pos[2])

  if gamestate == "main" then
    drawEnemy()
    drawMisc()
  elseif gamestate == "title" then
    drawTitleScreen()
  end
end
