require("common")

local alienships = {} -- list of alienship boxes
local alienship1Width, alienship1Height

-- spawning enemies
local spawnTimerMax = 10
local spawnTimerMin = 5
-- spawn enemy when this hits zero
local spawnTimer = 5
local alienship1InitialWidth, alienship1InitialHeight -- size of sprite when ship is spawned (smaller cause farther)
local numAlienship1Min = 1 -- number of alienship1s to spawn this time
local numAlienship1Max = 3

function loadEnemies()
  images.alienship1 = love.graphics.newImage("sprites/alienship1.png")

  alienship1Height = images.alienship1:getHeight()
  alienship1Width = images.alienship1:getWidth()
  alienship1InitialWidth = alienship1Width/8
  alienship1InitialHeight = alienship1Height/8
end

local function spawnEnemies(dt)
  if spawnTimer <= 0 then
    local spawnX = love.math.random(spawnRange.startX, spawnRange.endX - alienship1Width)
    local spawnY = love.math.random(spawnRange.startY, spawnRange.endY - alienship1Height)
    local numToSpawn = love.math.random(numAlienship1Min, numAlienship1Max)

    -- print(numToSpawn) -- checking how many spawn

    for i = 1, numToSpawn do
      alienship = {}
      alienship.x = spawnX
      alienship.y = spawnY
      alienship.w = alienship1InitialWidth
      alienship.h = alienship1InitialHeight
      table.insert(alienships, alienship)
    end

    spawnTimer = love.math.random(spawnTimerMin, spawnTimerMax)
  end

  spawnTimer = spawnTimer - dt
end

function updateEnemies(dt)
  spawnEnemies(dt)
  for _, ship in ipairs(alienships) do -- move ships when camera moves
    ship.x = ship.x + (panDirection['x'] * panSpeed) * dt
    ship.y = ship.y + (panDirection['y'] * panSpeed) * dt

    if ship.w == alienship1InitialWidth then -- zoom the ship if it just spawned
      cupid.tween(ship, 1, { w = alienship1Width}, "outSine")
      cupid.tween(ship, 1, { h = alienship1Height}, "outSine")
    end
  end
end

local function getScaled(image, boxWidth) -- dont need height cause ratio will remain same (for now)
  local scale = boxWidth/image:getWidth()
  return scale
end

function drawEnemies()
  for _, ship in ipairs(alienships) do
    local scale = getScaled(images.alienship1, ship.w)
    love.graphics.draw(images.alienship1, ship.x, ship.y, 0, scale, scale)
  end
end
