CANVAS_WIDTH, CANVAS_HEIGHT = 2400, 1200 -- NOT screen width and height

canvas_pos = {-800, -300} -- initial position of canvas origin

-- cursor coordinates beyond which the 'camera' stars panning in that direction
leftPanThreshold = 150
rightPanThreshold = 800 - 150
upwardPanThreshold = 150
downwardPanThreshold = 600 - 150

-- decide if mouse can shoot or not
canShoot = false -- set it to true at the beginning of love.update() and toggle off in other operations

-- enemy spawning
spawnRange = { -- corner points of the region within which enemies can spawn
  {leftPanThreshold, upwardPanThreshold}, -- topleft
  {rightPanThreshold, upwardPanThreshold}, -- topright
  {leftPanThreshold, downwardPanThreshold}, -- bottom left
  {rightPanThreshold, downwardPanThreshold}, -- bottom right
}
