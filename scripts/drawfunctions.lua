-- i want to keep some miscellaneous draw functions here
-- trying to reduce number of function calls (getWidth, etc) in loops
require("common")

local images = {}

-- guns
local turretGunY, rightTurretGunX, turretGunWidth

function loadDrawItems()
  images.turretGun = love.graphics.newImage("sprites/turret_gun.png")

  turretGunWidth = images.turretGun:getWidth()
  turretGunY = (300 - images.turretGun:getHeight()/2)
  rightTurretGunX = (800 - turretGunWidth)
end

function drawRangeGrid() -- the turret can only shoot when cursor is in this range
  love.graphics.setColor(26/255, 38/255, 79/255)
  love.graphics.line(leftPanThreshold, 0, leftPanThreshold, 600)
  love.graphics.line(rightPanThreshold, 0, rightPanThreshold, 600)
  love.graphics.line(0, upwardPanThreshold, 800, upwardPanThreshold)
  love.graphics.line(0, downwardPanThreshold, 800, downwardPanThreshold)
  love.graphics.setColor(1, 1, 1)
end

function drawGuns()
  love.graphics.draw(images.turretGun, 0, turretGunY) -- left gun
  love.graphics.draw(images.turretGun, rightTurretGunX, turretGunY, 0, -1, 1, turretGunWidth) -- right gun
end
