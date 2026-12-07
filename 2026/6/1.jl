dist = Dict{Int, Int}()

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


function bfs(corners, adj_list)
    q = Int[]
    for corner in corners
        push!(q, corner)
        dist[corner] = 0
    end

    while length(q) > 0
        curr = popfirst!(q)
        for next in adj_list[curr]
            if dist[next] == -1
                dist[next] = dist[curr] + 1
                push!(q, next)
            end
        end
    end
end


function main()
    in_deg, adj_list = read()
    corners = Int[]

    for id in keys(in_deg)
        if in_deg[id] == 2
            push!(corners, id)
        end

        dist[id] = -1
    end

    bfs(corners, adj_list)

    println(adj_list)
    println(in_deg)
    println(corners)

    println(dist)

    max_key = argmax(dist)

    println("Max el is $max_key")


end

main()