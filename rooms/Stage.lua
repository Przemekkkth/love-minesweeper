Stage = Object:extend()

function Stage:new()
    self.grid = Grid()
    self.stats = Stats()
    self.is_timer_running = false
    self.timer = Timer()
    self.result = ''
end

function Stage:update(dt)
    if input:pressed('left_button') then
        self:event_cell_reveal_ask()
    elseif input:pressed('right_button') then
        self:event_flag_toggle_ask()
    end
    self.timer:update(dt)
end

function Stage:draw()
    self.grid:draw_cells()
    self:draw_result()
    self:draw_stats()
end

function Stage:draw_result()
    if self.is_timer_running then
        love.graphics.setFont(BIG_FONT)
        local font_width = love.graphics.getFont():getWidth(self.result)
        love.graphics.print(self.result, SCREEN_WIDTH / 2 - font_width / 2, 50)  
      end
end

function Stage:draw_stats()
    love.graphics.setFont(DEFAULT_FONT)
    love.graphics.print('Mines: '..(STATS_MINE_COUNT - self.stats.flag_count), 10, 20)
end

function Stage:event_cell_reveal_ask()
    if self.is_timer_running then
        return
    end

    local x, y = self.grid:world_to_cell()
    if not self.grid:is_cell_position_valid(x, y) then
        return
    end

    if self.stats.first_click then
        self:event_mines_spawn({x = x, y = y})
        self.stats.first_click = false
    end

    local cell = self.grid.cells[y][x]
    if cell.state == CELL_STATES.Hidden then
        self:event_cell_reveal({x = x, y = y})
    end
end

function Stage:event_mines_spawn(safePosition)
    local placed = 0
    while placed < STATS_MINE_COUNT do
        local x = math.floor(random(1, GRID_SIZE))
        local y = math.floor(random(1, GRID_SIZE))

        local cell = self.grid.cells[y][x]
        if (x == safePosition.x and y == safePosition.y) or cell.mined then
        else
            cell.mined = true
            placed = placed + 1
        end
    end

    self:event_mines_spawn_set_adjacents()
end

function Stage:event_mines_spawn_set_adjacents()
    for y = 1, GRID_SIZE do
        for x = 1, GRID_SIZE do
            local cell = self.grid.cells[y][x]
            if cell.mined then
                cell.adjacentCount = -1
            else
                local count = 0
                for _, offset in ipairs(self:get_neighbor_offsets()) do
                    local neighborX = x + offset.x
                    local neighborY = y + offset.y

                    if neighborX > 0 and neighborX <= GRID_SIZE 
                                      and neighborY > 0 
                                      and neighborY <= GRID_SIZE and self.grid.cells[neighborY][neighborX].mined then
                        count = count + 1
                    end
                end

                cell.adjacentCount = count
            end
        end
    end
end

function Stage:get_neighbor_offsets()
    return {{x = -1, y = -1}, {x = 0, y = -1}, {x = 1, y = -1},
            {x = -1, y =  0},                  {x = 1, y =  0},
            {x = -1, y =  1}, {x = 0, y =  1}, {x = 1, y =  1}}
end

function Stage:event_cell_reveal(position)
    local cell = self.grid.cells[position.y][position.x]
    if cell.state == CELL_STATES.Revealed or cell.state == CELL_STATES.Flagged then
        return
    end

    cell.state = CELL_STATES.Revealed
    cell.visual.background.color = CELL_REVEALED_COLOR

    if cell.mined then
        self.result = 'You lose!'
        self:event_grid_reveal()
        self:restart_scene()
        return
    end

    if cell.adjacentCount == 0 then
        self:event_cell_reveal_adjacent_zeros(position)
    end

    if self:is_win() then
        self.result = 'You win!'
        self:event_cell_reveal()
        self:restart_scene()
    end
end

function Stage:event_cell_reveal_adjacent_zeros(position)
    for _, offset in ipairs(self:get_neighbor_offsets()) do
        local neighborPositionX = position.x + offset.x
        local neighborPositionY = position.y + offset.y

        if self.grid:is_cell_position_valid(neighborPositionX, neighborPositionY) then
            local cell = self.grid.cells[neighborPositionY][neighborPositionX]
            if (cell.state == CELL_STATES.Hidden or cell.state == CELL_STATES.Flagged) and not cell.mined then
                if cell.state == CELL_STATES.Flagged then
                    self.stats.flag_count = self.stats.flag_count - 1
                end

                cell.state = CELL_STATES.Revealed
                cell.visual.background.color = CELL_REVEALED_COLOR

                if cell.adjacentCount == 0 then
                    self:event_cell_reveal_adjacent_zeros({x = neighborPositionX, y = neighborPositionY})
                end
            end
        end
    end
end

function Stage:event_grid_reveal()
    for y = 1, GRID_SIZE do
        for x = 1, GRID_SIZE do
            local cell = self.grid.cells[y][x]
            if cell.mined then
                cell.state = CELL_STATES.Revealed
                cell.visual.background.color = CELL_REVEALED_COLOR
            end
        end
    end
end

function Stage:is_win()
    local revealed = 0
    for y = 1, GRID_SIZE do
        for x = 1, GRID_SIZE do
            local cell = self.grid.cells[y][x]
            if not cell.mined and cell.state == CELL_STATES.Releaved then
                revealed = revealed + 1
            end
        end
    end

    return (2*GRID_SIZE - STATS_MINE_COUNT) == 0
end

function Stage:restart_scene()
    self.is_timer_running = true
    self.timer:after(RESTART_COOLDOWN_DURATION, function() go_to_room('Stage') end)
end

function Stage:event_flag_toggle_ask()
    if self.is_timer_running then
        return
    end

    local x, y = self.grid:world_to_cell()
    if not self.grid:is_cell_position_valid(x, y) then
        return
    end

    self:event_flag_toggle({x = x, y = y})
end

function Stage:event_flag_toggle(position)
    local cell = self.grid.cells[position.y][position.x]
    if cell.state == CELL_STATES.Revealed then
        return
    end

    if cell.state == CELL_STATES.Hidden then
        cell.state = CELL_STATES.Flagged
        self.stats.flag_count = self.stats.flag_count + 1
        cell.visual.background.color = CELL_REVEALED_COLOR
    elseif cell.state == CELL_STATES.Flagged then
        cell.state = CELL_STATES.Hidden
        self.stats.flag_count = self.stats.flag_count - 1
        cell.visual.background.color = CELL_HIDDEN_COLOR
    end
end
