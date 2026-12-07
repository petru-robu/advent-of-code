coords = Dict{Int, Tuple{Int, Int}}()
grid = Dict{Tuple{Int, Int}, Int}()


function read()
    adj_list = Dict{Int, Vector{Int}}()
    in_deg = Dict{Int, Int}()
    lines = readlines("./input")
    for line in lines
        toks = split(line, '-')
        id = parse(Int, toks[1])
        neighbours = toks[2]
        str_nlist = split(neighbours, ',')
        nlist = [parse(Int, neigh) for neigh in str_nlist]

        # println(id, " ", nlist)
        if !haskey(adj_list, id)
            adj_list[id] = Int[]
        end
        append!(adj_list[id], nlist)

        for neigh in nlist
            if !haskey(adj_list, neigh)
                adj_list[neigh] = Int[]
            end
            push!(adj_list[neigh], id)
        end
    end

    # print(adj_list)

    for id in keys(adj_list)
        adj_list[id] = sort(unique(adj_list[id]))
        in_deg[id] = length(adj_list[id])
    end

    return in_deg, adj_list
end

function place(node, pos)
    coords[node] = pos
    grid[pos] = node
end

function build_grid(corner, adj, in_deg)
    place(corner, (0, 0))
    n1, n2 = adj[corner]
    place(n1, (1, 0))
    place(n2, (0, 1))

    # 1. Walk along the top edge (v = 0) until we hit the top-right corner (degree 2)
    u = 1
    while in_deg[grid[(u, 0)]] != 2
        curr = grid[(u, 0)]
        for cand in adj[curr]
            # Top-edge nodes all have degree 3 (or 2 at the far corner)
            if !haskey(coords, cand) && in_deg[cand] <= 3
                place(cand, (u + 1, 0))
                u += 1
                break
            end
        end
    end
    width = u + 1

    # 2. Fill each subsequent row v = 1, 2, ... top-to-bottom
    v = 1
    while true
        # Fill u = 1 .. width-1 using (u-1, v) and (u, v-1)
        for col in 1:(width - 1)
            left_node = grid[(col - 1, v)]
            up_node   = grid[(col, v - 1)]
            for cand in adj[left_node]
                if !haskey(coords, cand) && (cand in adj[up_node])
                    place(cand, (col, v))
                    break
                end
            end
        end

        # Step down to (0, v + 1) from (0, v); stop if (0, v) was the bottom-left corner
        curr_left = grid[(0, v)]
        next_left = nothing
        for cand in adj[curr_left]
            if !haskey(coords, cand)
                next_left = cand
                break
            end
        end

        isnothing(next_left) && break
        v += 1
        place(next_left, (0, v))
    end
end


function translate(target_id)
    u1, v1 = coords[1]
    u2, v2 = coords[2]
    u3, v3 = coords[3]

    A = [
        u1 v1 1;
        u2 v2 1;
        u3 v3 1
    ]

    target_X = [47, 29, 56]
    target_Y = [30, 59, 35]

    # solve the system
    params_X = A \ target_X
    params_Y = A \ target_Y

    u, v = coords[target_id]
    X = round(Int, params_X[1] * u + params_X[2] * v + params_X[3])
    Y = round(Int, params_Y[1] * u + params_Y[2] * v + params_Y[3])

    return (X, Y)
end


function main()
    in_deg, adj_list = read()
    corners = Int[]

    for id in keys(in_deg)
        if in_deg[id] == 2
            push!(corners, id)
        end
    end

    build_grid(corners[1], adj_list, in_deg)
    # print(coords)

    tr = translate(2026)
    print(tr)

end

main()