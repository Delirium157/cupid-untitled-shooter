require("common")
require("scripts.sound")

local alienshipSprite
local destroyedSprite
local alienshipWidth, alienshipHeight
local newSpawned = false

-- ship indicators
indicatorSprite = nil
indicatorSpriteWidth, indicatorSpriteHeight = 0, 0
local boxTopLeft = {x = 0, y = 0, w = 150, h = 150}
local boxTopRight = {x = rightPanThreshold, y = 0, w = 150, h = 150}
local boxBottomLeft = {x = 0, y = downwardPanThreshold, w = 150, h = 150}
local boxBottomRight = {x = rightPanThreshold, y = downwardPanThreshold, w = 150, h = 150}

local spawnTimer, spawnTimerMin, spawnTimerMax = 5, 5, 7
local numToSpawn, minToSpawn, maxToSpawn = 0, 1, 4
-- has 'x, y, w, h' and 'frame' (for its current animation frame) and 'offsetX, offsetY' (used for drawing)
-- destroyed = false (change sprite when destroyed)
-- indicator = {x, y, visible-boolean, rotation}
alienships = {} -- not local, being used in drawfunctions.lua

local alienshipDamageMin, alienshipDamageMax = 4,6

--for animation
local time = 0
local destroyedAnimTimer = 0 -- separate timer for ship destruction rip

function loadEnemy()
  alienshipSprite = cupid.sprite("sprites/spaceship1-sheet.png")
  destroyedSprite = cupid.sprite("sprites/spaceship1-destroyed.png")
  alienshipWidth = alienshipSprite.image:getWidth()/alienshipSprite.frames
  alienshipHeight = alienshipSprite.image:getHeight()
  indicatorSpriteWidth = indicatorSprite.image:getWidth()/2
  indicatorSpriteHeight = indicatorSprite.image:getHeight()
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
        destroyed = false,
        indicator = {
          x = spawnX, y = spawnY,
          visible = false, rotation = 0
        }
      }
      table.insert(alienships, ship)
    end
    spawnTimer = love.math.random(spawnTimerMin, spawnTimerMax)
    playSound(audio.shipSpawned)
    newSpawned = true
  else
    newSpawned = false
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

local destroyedframe = 1
local function hurtIfShot(i, ship, dt)
  if cupid.pointInside(ship, mouseX, mouseY) and shooting then
    ship.destroyed = true
    shipsDestroyed = shipsDestroyed + 1
  end
  if ship.destroyed and destroyedframe < destroyedSprite.frames then
    destroyedAnimTimer = destroyedAnimTimer + dt
    destroyedframe = math.floor(destroyedAnimTimer * destroyedSprite.fps) % destroyedSprite.frames + 1
  elseif ship.destroyed and destroyedframe == destroyedSprite.frames then
    table.remove(alienships, i)
    destroyedAnimTimer = 0
    destroyedframe = 1
  end
end

local function updateIndicator(ship, dt)
  if newSpawned then
    if ship.x > 800 then
      ship.indicator.x = 800 - indicatorSpriteWidth/2
    elseif ship.x < 0 then
      ship.indicator.x = indicatorSpriteWidth/2
    end
  
    if ship.y > 600  then
      ship.indicator.y = 600 - indicatorSpriteHeight
    elseif ship.y < 0 then
      ship.indicator.y = 0
    end
  end
  
  if panDirection.x ~= 0 then
    if ship.indicator.x < ship.x then
      ship.indicator.x = math.min(ship.indicator.x + panSpeed * dt, 800 - indicatorSpriteWidth/2)
    elseif ship.indicator.x > ship.x then
      ship.indicator.x = math.max(ship.indicator.x - panSpeed * dt, indicatorSpriteWidth/2)
    end
  end

  if panDirection.y ~= 0 then
    if ship.indicator.y < ship.y  then
      ship.indicator.y = math.min(ship.indicator.y + panSpeed * dt, 600 - indicatorSpriteHeight)
    elseif ship.indicator.y > ship.y then
      ship.indicator.y = math.max(ship.indicator.y - panSpeed * dt, 0)
    end
  end
  
  if cupid.pointInside(boxTopLeft, ship.indicator.x, ship.indicator.y) then
    ship.indicator.rotation = -math.pi/4
  elseif cupid.pointInside(boxTopRight, ship.indicator.x, ship.indicator.y) then
    ship.indicator.rotation = math.pi/4
  elseif cupid.pointInside(boxBottomLeft, ship.indicator.x, ship.indicator.y) then
    ship.indicator.rotation = -(3*math.pi)/4
  elseif cupid.pointInside(boxBottomRight, ship.indicator.x, ship.indicator.y) then
    ship.indicator.rotation = (3*math.pi)/4
  elseif ship.indicator.y < upwardPanThreshold then ship.indicator.rotation = 0
  elseif ship.indicator.y > downwardPanThreshold then ship.indicator.rotation = math.pi
  elseif ship.indicator.x < leftPanThreshold then ship.indicator.rotation = -math.pi/2
  elseif ship.indicator.x > rightPanThreshold then ship.indicator.rotation = math.pi/2
  end
end

function updateEnemy(dt)
  time = time + dt
  moveSpawnRange()
  spawnEnemy(dt)
  for i, ship in ipairs(alienships) do
    updatePosition(ship, dt)
    updateIndicator(ship, dt)
    if ship.w == alienshipWidth/8 then -- checking if a ship just spawned in
      cupid.tween(ship, 0.7, {w = alienshipWidth, h = alienshipHeight}, "outSine", alignOrigin)
    elseif ship.w == alienshipWidth then -- the ship has fully zoomed in
      beginAttack(ship, dt)
      hurtIfShot(i, ship, dt)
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
    if ship.destroyed then
      love.graphics.draw(destroyedSprite.image, alienshipSprite.quads[destroyedframe], ship.x, ship.y, 0, 1, 1, ship.offsetX, ship.offsetY)
    else
      -- only draw ships if they're on screen (probably improves performance idk)
      if cupid.rectsOverlap(ship.x, ship.y, ship.w, ship.h, 0, 0, 800, 600) then
        drawShip(ship)
        ship.indicator.visible = false -- no need to draw indicators when ship is on-screen
      else
        ship.indicator.visible = true -- cant directly draw here cause i need em to be drawn AFTER the guns
      end
    end
  end
end
