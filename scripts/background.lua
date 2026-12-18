require("common")

-- stars
local starRadius = 2
local minStars = 200
local maxStars = 220
local stars = {} -- a list of coordinates of stars

-- background panning
local panSpeed = 300
local isPanning = false -- play a whirring sound if true

local function generateStars()
  local numStars = love.math.random(minStars, maxStars)
  for i = 1, numStars do
    local x = love.math.random(0, CANVAS_WIDTH)
    local y = love.math.random(0, CANVAS_HEIGHT)
    table.insert(stars, {x, y})
  end
end

local function drawStars()
  love.graphics.clear(0, 0, 0, 0)
  love.graphics.setBlendMode("alpha")
  love.graphics.setColor(221/255, 190/255, 218/255)
  for _, point in ipairs(stars) do
    love.graphics.circle("fill", point[1], point[2], starRadius)
  end
end

function getBackgroundStars()
  local starBackground = love.graphics.newCanvas(CANVAS_WIDTH, CANVAS_HEIGHT)
  generateStars()
  starBackground:renderTo(drawStars)
  return starBackground
end

-- im hardcoding values: fix later maybe
function panBackground(bg, dt)
  isPanning = false

  local mouseX = love.mouse.getX()
  local mouseY = love.mouse.getY()

  if mouseX < leftPanThreshold then
    canvas_pos[1] = math.min(canvas_pos[1] + panSpeed * dt, 0) -- move background image to the right
    isPanning = true
  elseif mouseX > rightPanThreshold then
    canvas_pos[1] = math.max(canvas_pos[1] - panSpeed * dt, -1600) -- move background image to the left
    isPanning = true
  end

  if mouseY < upwardPanThreshold then
    canvas_pos[2] = math.min(canvas_pos[2] + panSpeed * dt, 0) -- move bg image downwards
    isPanning = true
  elseif mouseY > downwardPanThreshold then
    canvas_pos[2] = math.max(canvas_pos[2] - panSpeed * dt, -600)
    isPanning = true
  end

  if isPanning then canShoot = false end
end
