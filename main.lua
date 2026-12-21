require("common")
require("scripts.background")
require("scripts.drawfunctions")
require("scripts.enemies")
require("scripts.input")

-- images
local bg
local crosshairEnabledImage, crosshairDisabledImage

--objects
local cursor

function love.load()
  love.graphics.setDefaultFilter("nearest", "nearest")
  loadDrawItems()
  loadEnemies()
  loadInput()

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

function love.update(dt)
  cupid.update(dt)
  getInput(dt)
  updateMovingOrigin(dt)

  canShoot = true
  panBackground(bg, dt)
  updateEnemies(dt)

  drawUpdate(dt)

  if not canShoot then love.mouse.setCursor(crosshairDisabled) else love.mouse.setCursor(crosshairEnabled) end
end

function love.draw()
  love.graphics.print("Current FPS: "..tostring(love.timer.getFPS()), 10, 10)
  love.graphics.clear(9/255, 6/255, 25/255)

  love.graphics.setBlendMode("alpha", "premultiplied")
  love.graphics.setColor(1, 1, 1, 1) -- prevent canvas tinting
  love.graphics.draw(bg, canvas_pos[1], canvas_pos[2])

  drawEnemies()
  drawMisc()
end
