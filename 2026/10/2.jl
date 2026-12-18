using DataStructures

UP, DOWN, LEFT, RIGHT = 1, 2, 3, 4
DIRS = [UP, DOWN, LEFT, RIGHT]

function read()
    lines = readlines("./input")
    current = Vector{Char}[]
    maps = Vector{Vector{Vector{Char}}}()

    for line in lines
        if isempty(strip(line))
            if !isempty(current)
                push!(maps, current)
                current = Vector{Char}[]
            end
        else
            push!(current, collect(line))
        end
    end

    if !isempty(current)
        push!(maps, collect(current))
    end

    return maps
end

function display_map(map)
    for line in map
        str_line = join(line)
        println(str_line)
    end
    println()
end

function find_robots(map)
    robots = Tuple{Int, Int}[]
    n = length(map)
    m = length(map[1])

    for i in 1:n
        for j in 1:m
            if map[i][j] == '@'
                push!(robots, (i, j))
            end
        end
    end

    return robots
end

function find_shelters(map)
    shelters = Tuple{Int, Int}[]
    n = length(map)
    m = length(map[1])

    for i in 1:n
        for j in 1:m
            if map[i][j] == 'S'
                push!(shelters, (i, j))
            end
        end
    end

    return shelters
end

function is_crystal(map, i, j)
    return map[i][j] == '#'
end

function compute_flattened_mappings(map)
    pos_to_id = Dict{Tuple{Int, Int}, Int}()
    id_to_pos = Dict{Int, Tuple{Int, Int}}()

    n, m = length(map), length(map[1])

    id = 1
    for i in 1:n
        for j in 1:m
            if !is_crystal(map, i, j)
                pos_to_id[(i, j)] = id
                id_to_pos[id] = (i, j)
                id += 1
            end
        end
    end

    return pos_to_id, id_to_pos
end

function precompute_moves(map, pos_to_id, id_to_pos)
    n, m = length(map), length(map[1])

    ids_len = length(pos_to_id)

    moves = fill(0, ids_len, length(DIRS))

    for id in keys(id_to_pos)
        x, y = id_to_pos[id]
        for (k, (dx, dy)) in enumerate([(-1, 0), (1, 0), (0, -1), (0, 1)])
            if haskey(pos_to_id, (x + dx, y + dy))
                moves[id, k] = pos_to_id[(x + dx, y + dy)]
            else
                moves[id, k] = id
            end
        end
    end

    return moves
end

function precompute_shelter_dist(moves, id_to_pos, shelters_ids)
    ids_len = length(id_to_pos)
    dist = fill(-1, ids_len)

    queue = Int[]

    for sh_id in shelters_ids
        push!(queue, sh_id)
        dist[sh_id] = 0
    end
    
    while length(queue) > 0
        curr_id = popfirst!(queue)

        for dir in DIRS
            next_id  = moves[curr_id, dir]
            if dist[next_id] != -1 || next_id == curr_id
                continue
            end 

            push!(queue, next_id)
            dist[next_id] = dist[curr_id] + 1
        end
    end 

    return dist
end

# ------------- Astar ---------------
function is_goal_state(state, dist)
    for curr_rid in state
        if dist[curr_rid] != 0
            return false
        end
    end
    return true
end

function h(state, dist)
    m = 0
    for c in state
        d = dist[c]
        if d > m
            m = d
        end
    end
    return m
end

function astar(start_state, moves, dist)
    State = typeof(start_state)
    g_score = Dict{State, Int}()

    pq = BinaryMinHeap{Tuple{Int, Int, State}}()
    push!(pq, (h(start_state, dist), 0, start_state))
    g_score[start_state] = 0

    while !isempty(pq)
        f, g, curr = pop!(pq)

        if is_goal_state(curr, dist)
            return g
        end

        if g > g_score[curr]
            continue
        end

        for dir in DIRS
            # comp. next state
            next_state = map(id -> moves[id, dir], curr)

            if next_state == curr
                continue
            end

            new_g = g + 1   

            if new_g < get(g_score, next_state, typemax(Int))
                g_score[next_state] = new_g
                new_f = new_g + h(next_state, dist)
                push!(pq, (new_f, new_g, next_state))
            end
        end
    end

    return -1
end

function solve_map(map)
    n, m = length(map), length(map[1])

    robots_2d = find_robots(map)
    shelters_2d = find_shelters(map)
    N, M = length(robots_2d), length(shelters_2d)

    #------------ INDEX MAP WITH IDs -----------
    pos_to_id, id_to_pos = compute_flattened_mappings(map)
    # for i in 1:n
    #     for j in 1:m
    #         if haskey(pos_to_id, (i, j))
    #             pos = pos_to_id[(i, j)]
    #             println("Pos $i,$j has id: $pos")
    #         end
    #     end
    # end

    #------------ ROBOTS AND SHELTERS IDs -----------
    robots_ids = Set{Int}()
    shelters_ids = Set{Int}()
    for rpos in robots_2d
        push!(robots_ids, pos_to_id[rpos])
    end
    for spos in shelters_2d
        push!(shelters_ids, pos_to_id[spos])
    end

    print("Robots at: ")
    for rid in robots_ids
        print("$rid ")
    end
    println()

    print("Shelters at: ")
    for sid in shelters_ids
        print("$sid ")
    end
    println()

    #------------ PRECOMPUTED MOVES ------------
    moves = precompute_moves(map, pos_to_id, id_to_pos)
    # println(moves[7, DOWN])


    # ----------- MIN DIST TO SHELTERS INDEPENDENT ---------
    dist = precompute_shelter_dist(moves, id_to_pos, shelters_ids)
    # println(dist[8])

    # ----------- A STAR ------------
    start_state = Tuple(sort!(collect(robots_ids)))
    min_dist = astar(start_state, moves, dist)

    println(min_dist)
    return min_dist
end

function main()
    maps = read()

    total = 1
    for map in maps
        curr = solve_map(map)
        total *= curr
    end
    println("Total: $total")
end

main()