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

function min_dist_to_shelters(map, shelters, robot)
    queue = Tuple{Int, Int}[]
    n = length(map)
    m = length(map[1])

    dist = fill(-1, n, m)
    dist[robot[1], robot[2]] = 0

    push!(queue, robot)
    while length(queue) > 0
        curr_x, curr_y = popfirst!(queue)
        for (dx, dy) in [(-1, 0), (1, 0), (0, 1), (0, -1)]
            new_x, new_y = curr_x + dx, curr_y + dy
            
            if new_x > n || new_x < 1 || new_y > m || new_y < 1
                continue
            end

            if dist[new_x, new_y] != -1
                continue
            end

            if is_crystal(map, new_x, new_y)
                continue
            end

            push!(queue, (new_x, new_y))
            dist[new_x, new_y] = dist[curr_x, curr_y] + 1
        end
    end

    p = length(shelters)
    dist_sh = fill(-1, p)

    for i in 1:p
        dist_sh[i] = dist[shelters[i][1], shelters[i][2]]
    end

    return dist_sh
end

function solve_map(map)
    robots = find_robots(map)
    shelters = find_shelters(map)

    N = length(robots)
    M = length(shelters)

    dist = fill(0, N, M)

    for ridx in 1:N
        robot = robots[ridx]
        dist_sh = min_dist_to_shelters(map, shelters, robot)
    
        for sidx in 1:M
            dist[ridx, sidx] = dist_sh[sidx]
        end
    end

    for ridx in 1:N
        for sidx in 1:M
            print(dist[ridx, sidx])
            print(" ")
        end
        println()
    end

    # bitmask dp
    INF = div(typemax(Int), 4)
    dp = fill(INF, 1 << M)
    dp[1] = 0 # mask = 0 stored at idx = 1

    for mask in 0 : (1<<M) - 1
        curr = dp[mask + 1]
        if curr == INF
            continue
        end

        k = count_ones(mask) + 1

        if k > N
            continue
        end

        for j in 1:M
            if dist[k, j] == -1
                continue
            end

            bit = 1 << (j - 1)
            if (mask & bit) == 0
                # place robot on j
                
                cost = curr + dist[k, j]
                new_mask = mask | bit
                dp[new_mask + 1] = min(dp[new_mask + 1], cost)
            end
        end
    end

    ans = INF
    for mask in 0 : (1 << M) - 1
        if count_ones(mask) == N
            ans = min(ans, dp[mask + 1])
        end
    end

    println("Ans: $ans")
    println()
    return ans
end

function main()
    maps = read()
    # display_map(maps[1])

    total = 1
    for map in maps
        curr = solve_map(map)
        total *= curr
    end

    println("Total: $total")
end

main()