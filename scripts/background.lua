require("common")

-- stars
local starRadius = 2
local minStars = 200
local maxStars = 220
local stars = {} -- a list of coordinates of stars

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
  panDirection['x'] = 0
  panDirection['y'] = 0
  isPanning = false

  local mouseX = love.mouse.getX()
  local mouseY = love.mouse.getY()

  if mouseX < leftPanThreshold then
    canShoot = false
    canvas_pos[1] = math.min(canvas_pos[1] + panSpeed * dt, CANVAS_RIGHT_LIMIT) -- move background image to the right
    if canvas_pos[1] ~= 0 then
      isPanning = true
      panDirection['x'] = 1
    end
  elseif mouseX > rightPanThreshold then
    canShoot = false
    canvas_pos[1] = math.max(canvas_pos[1] - panSpeed * dt, CANVAS_LEFT_LIMIT) -- move background image to the left
    if canvas_pos[1] ~= -1600 then
      isPanning = true
      panDirection['x'] = -1
    end
  end

  if mouseY < upwardPanThreshold then
    canShoot = false
    canvas_pos[2] = math.min(canvas_pos[2] + panSpeed * dt, CANVAS_DOWN_LIMIT) -- move bg image downwards
    if canvas_pos[2] ~= 0 then
      isPanning = true
      panDirection['y'] = 1
    end
  elseif mouseY > downwardPanThreshold then
    canShoot = false
    canvas_pos[2] = math.max(canvas_pos[2] - panSpeed * dt, CANVAS_UP_LIMIT) -- move bg upwards
    if canvas_pos[2] ~= -600 then
      isPanning = true
      panDirection['y'] = -1
    end
  end
end
