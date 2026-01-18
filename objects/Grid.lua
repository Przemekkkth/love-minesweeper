Grid = Object:extend()

function Grid:new()
    self:init_cells()
end


function Grid:init_cells()
    local origin = self:get_grid_origin()

    self.cells = {}
    for y = 1, GRID_SIZE do
        self.cells[y] = {}
        for x = 1, GRID_SIZE do
            local offset = {x = (x - 1) * CELL_SIZE, y = (y - 1) * CELL_SIZE}
            self.cells[y][x] = Cell()
            local cell = self.cells[y][x]
            
            cell.visual.x = origin.x + offset.x 
            cell.visual.y = origin.y + offset.y
        end
    end
end

function Grid:draw_cells()
    for y = 1, GRID_SIZE do
        for x = 1, GRID_SIZE do
            local cell = self.cells[y][x]
            cell:draw()
        end
    end
end

function Grid:get_grid_origin()
    local origin = {x = (SCREEN_WIDTH - GRID_SIZE * CELL_SIZE) / 2,
                    y = (SCREEN_HEIGHT - GRID_SIZE * CELL_SIZE) / 2}
    return origin
end

function Grid:world_to_cell()
    local x, y = love.mouse.getPosition()
    x = x - self:get_grid_origin().x
    y = y - self:get_grid_origin().y
    x = math.floor(x / CELL_SIZE) + 1
    y = math.floor(y / CELL_SIZE) + 1
    return x, y
end

function Grid:is_cell_position_valid(x, y)
    return x >= 1 and x <= GRID_SIZE and y >= 1 and y <= GRID_SIZE
end