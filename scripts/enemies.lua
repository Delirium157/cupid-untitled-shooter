require("common")

local alienship1Sprite
local alienships = {} -- list of alienship boxes
local alienship1Width, alienship1Height

-- spawning enemies
local spawnTimerMax = 12 -- in seconds
local spawnTimerMin = 7
local spawnTimer = 5
-- spawn enemy when this hits zero
local alienship1InitialWidth, alienship1InitialHeight -- size of sprite when ship is spawned (smaller cause farther)
local numAlienship1Min = 2 -- number of alienship1s to spawn this time
local numAlienship1Max = 3

function loadEnemies()
  alienship1Sprite = cupid.sprite("sprites/spaceship1-sheet.png")
  images.alienship1 = love.graphics.newImage("sprites/alienship1.png")

  alienship1Height = images.alienship1:getHeight()
  alienship1Width = images.alienship1:getWidth()
  alienship1InitialWidth = alienship1Width/8
  alienship1InitialHeight = alienship1Height/8
end

local function updateSpawnRange()
  spawnRange.startX = MOVING_ORIGIN.x + (-800 + leftPanThreshold)
  spawnRange.endX = MOVING_ORIGIN.x + (-CANVAS_LEFT_LIMIT - 150)
  spawnRange.startY = MOVING_ORIGIN.y + (-300 + upwardPanThreshold)
  spawnRange.endY = MOVING_ORIGIN.y + (-CANVAS_UP_LIMIT + 150)
end

local function spawnEnemies(dt)
  if spawnTimer <= 0 then
    local numToSpawn = love.math.random(numAlienship1Min, numAlienship1Max)
    -- print(numToSpawn)
    for i = 1, numToSpawn do
      local spawnX = love.math.random(spawnRange.startX, spawnRange.endX - alienship1Width/2)
      local spawnY = love.math.random(spawnRange.startY, spawnRange.endY - alienship1Height/2)
      local alienship = {}
      alienship.x = spawnX
      alienship.y = spawnY
      alienship.w = alienship1InitialWidth
      alienship.h = alienship1InitialHeight
      table.insert(alienships, alienship)
      -- print(spawnX, spawnY)
    end
    spawnTimer = love.math.random(spawnTimerMin, spawnTimerMax)
  end
end

local function animateEnemy(dt)

end

function updateEnemies(dt)
  updateSpawnRange()
  spawnTimer = spawnTimer - dt

  spawnEnemies()

  for i, ship in ipairs(alienships) do -- move ships when camera moves
    ship.x = ship.x + (panDirection['x'] * panSpeed) * dt
    ship.y = ship.y + (panDirection['y'] * panSpeed) * dt

    if ship.w == alienship1InitialWidth then -- zoom the ship if it just spawned
      cupid.tween(ship, 1, { w = alienship1Width}, "outSine")
      cupid.tween(ship, 1, { h = alienship1Height}, "outSine")
    else

    end

    -- since the drawing is offset, the 'ship' box is not completely overlapping the image player sees
    -- doing this every frame feels resource-intensive, find better way
    collisionBox = {
      x = ship.x - alienship1Width/2,
      y = ship.y - alienship1Height/2,
      w = ship.w,
      h = ship.h}
    if cupid.pointInside(collisionBox, mouseX, mouseY) and shooting then
      table.remove(alienships, i)
    end
  end
end

local function getScaled(image, box)
  local scaleX = box.w/image:getWidth()
  local scaleY = box.h/image:getHeight()

  return scaleX /alienship1Sprite.frames, scaleY / alienship1Sprite.frames
end

function drawEnemies()
  for _, ship in ipairs(alienships) do
    local scaleX, scaleY = getScaled(images.alienship1, ship)
    -- origin offset so the zoom-in is centered and doesn't look like diagonally stretching an image
    love.graphics.draw(alienship1Sprite.image, alienship1Sprite.quads[1], ship.x, ship.y, 0, scaleX, scaleY, alienship1Width/2, alienship1Height/2)
    -- love.graphics.draw(images.alienship1, ship.x, ship.y, 0, scaleX, scaleY, alienship1Width/2, alienship1Height/2)
  end
end
