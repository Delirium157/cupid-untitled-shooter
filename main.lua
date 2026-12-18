local cupid = require("cupid")
require("scripts.background")
require("scripts.drawfunctions")

-- images
local bg
local images = {}
local crosshairEnabledImage, crosshairDisabledImage

--objects
local cursor

function love.load()
  love.graphics.setDefaultFilter("nearest", "nearest")
  loadDrawItems()

  bg = getBackgroundStars()
  crosshairEnabledImage = love.image.newImageData("sprites/crosshair_shoot.png")
  crosshairDisabledImage = love.image.newImageData("sprites/crosshair_noShoot.png")

  crosshairEnabled = love.mouse.newCursor(crosshairEnabledImage, 15, 15)
  crosshairDisabled = love.mouse.newCursor(crosshairDisabledImage, 15, 15)

  love.mouse.setCursor(crosshairDisabled)
  love.mouse.setPosition(400, 300)
end

function love.update(dt)
  cupid.update(dt)

  canShoot = true
  panBackground(bg, dt)

  if not canShoot then love.mouse.setCursor(crosshairDisabled) else love.mouse.setCursor(crosshairEnabled) end
end

function love.draw()
  love.graphics.clear(9/255, 6/255, 25/255)

  love.graphics.setBlendMode("alpha", "premultiplied")
  love.graphics.setColor(1, 1, 1, 1) -- prevent canvas tinting
  love.graphics.draw(bg, canvas_pos[1], canvas_pos[2])
  drawRangeGrid()

  drawGuns()
end
