cupid = require("cupid")

images = {} -- store images

CANVAS_WIDTH, CANVAS_HEIGHT = 2400, 1200 -- NOT screen width and height

canvas_pos = {-800, -300} -- initial position of canvas origin

-- cursor coordinates beyond which the 'camera' stars panning in that direction
leftPanThreshold = 150
rightPanThreshold = 800 - 150
upwardPanThreshold = 150
downwardPanThreshold = 600 - 150

panSpeed = 300
isPanning = false -- play a whirring sound if true
panDirection = { -- helps pan enemies and such around
  ['x'] = 0, -- values can be -1, 0, or 1
  ['y'] = 0
}

-- decide if mouse can shoot or not
canShoot = false -- set it to true at the beginning of love.update() and toggle off in other operations

-- enemy spawning
-- FIXME - they spawn out of bounds
spawnRange = { }
spawnRange.startX = -1600 + leftPanThreshold
spawnRange.endX = CANVAS_WIDTH - rightPanThreshold
spawnRange.startY = -600 + upwardPanThreshold
spawnRange.endY = CANVAS_HEIGHT - downwardPanThreshold
