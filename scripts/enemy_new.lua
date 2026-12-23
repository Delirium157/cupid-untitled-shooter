require("common")

local alienshipSprite
local alienshipWidth, alienshipHeight

local spawnTimer, spawnTimerMin, spawnTimerMax = 5, 7, 12
local numToSpawn, minToSpawn, maxToSpawn = 0, 1, 4
-- has 'x, y, w, h' and 'frame' (for its current animation frame) and 'offsetX, offsetY' (used for drawing)
local alienships = {}

local alienshipDamageMin, alienshipDamageMax = 4,6

--for animation
local time = 0

function loadEnemy()
  alienshipSprite = cupid.sprite("sprites/spaceship1-sheet.png")
  alienshipWidth = alienshipSprite.image:getWidth()/alienshipSprite.frames
  alienshipHeight = alienshipSprite.image:getHeight()
end

local function updatePosition(box, dt)
  -- box is any table with x and y
  if isPanning then
    box.x = box.x + (panDirection.x * panSpeed) * dt
    box.y = box.y + (panDirection.y * panSpeed) * dt
  end
end

local function spawnEnemy(dt)
  spawnTimer = spawnTimer - dt
  if spawnTimer <= 0 then
    numToSpawn = love.math.random(minToSpawn, maxToSpawn)
    for i = 1, numToSpawn do
      local spawnX = love.math.random(spawnRange.startX, spawnRange.endX - alienshipWidth)
      local spawnY = love.math.random(spawnRange.startY, spawnRange.endY - alienshipHeight)
      ship = {
        x = spawnX, y = spawnY, w = alienshipWidth/8, h = alienshipHeight/8,
        frame = 1, offsetX = alienshipWidth/2, offsetY = alienshipHeight/2,
      }
      table.insert(alienships, ship)
    end
    spawnTimer = love.math.random(spawnTimerMin, spawnTimerMax)
  end
end

local function alignOrigin(ship)
  -- since the ship is being initially drawn at an offset for a better zoom-in effect, the origin ends up
  -- being at the center of the image
  ship.x = ship.x - ship.offsetX
  ship.y = ship.y - ship.offsetY
  ship.offsetX = 0
  ship.offsetY = 0
end

local function moveSpawnRange() -- move the spawning region to be relative to MOVING_ORIGIN not the top-left of screen
  spawnRange.startX = canvas_pos[1] + leftPanThreshold + alienshipWidth/2
  spawnRange.endX = MOVING_ORIGIN.x + (-CANVAS_LEFT_LIMIT - 150)
  spawnRange.startY = canvas_pos[2] + upwardPanThreshold + alienshipHeight/2
  spawnRange.endY = MOVING_ORIGIN.y + (-CANVAS_UP_LIMIT + 150)
end

local function beginAttack(ship, dt)
  -- all the ships will still have the same frame at a given time, fix later
  ship.frame = math.floor(time * alienshipSprite.fps) % alienshipSprite.frames + 1
  damageThisFrame = damageThisFrame + love.math.random(alienshipDamageMin, alienshipDamageMax)
end

local function hurtIfShot(i, ship)
  if cupid.pointInside(ship, mouseX, mouseY) and shooting then
    table.remove(alienships, i)
  end
end

function updateEnemy(dt)
  time = time + dt
  moveSpawnRange()
  spawnEnemy(dt)
  for i, ship in ipairs(alienships) do
    updatePosition(ship, dt)
    if ship.w == alienshipWidth/8 then -- checking if a ship just spawned in
      cupid.tween(ship, 0.7, {w = alienshipWidth, h = alienshipHeight}, "outSine", alignOrigin)
    elseif ship.w == alienshipWidth then -- the ship has fully zoomed in
      beginAttack(ship, dt)
      hurtIfShot(i, ship)
    end
  end
end

local function drawShip(ship)
  local scaleX = ship.w/alienshipWidth
  local scaleY = ship.h/alienshipHeight

  love.graphics.draw(alienshipSprite.image, alienshipSprite.quads[ship.frame], ship.x, ship.y, 0, scaleX, scaleY, ship.offsetX, ship.offsetY)
end

function drawEnemy()
  for _, ship in ipairs(alienships) do
    drawShip(ship)
  end
end
