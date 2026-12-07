@enum LineType EXACT OFFSET BETWEEN UNKNOWN
coords = Dict{String, Tuple{Int, Int}}()
between = Dict{String, Tuple{String, String}}()
offset = Dict{String, Tuple{String, Tuple{Int, Int}}}()

function line_type(line)
    if contains(line, "is between")
        return BETWEEN
    end
    if contains(line, "is at")
        return EXACT
    end
    if contains(line, "from")
        return OFFSET
    end
    return UNKNOWN
end

function parse_exact(line)
    if line_type(line) != EXACT
        println("Dispatch error!")
        return
    end

    loc, unparsed_coords = split(line, " is at ")
    unp_c1, unp_c2 = split(unparsed_coords, ",")
    c1 = parse(Int, unp_c1)
    c2 = parse(Int, unp_c2)
    coords[loc] = (c1, c2)
    return loc, c1, c2
end

function parse_between(line)
    if line_type(line) != BETWEEN
        println("Dispatch error!")
        return
    end
    
    loc, unparsed_locs = split(line, " is between ")
    bloc1, bloc2 = split(unparsed_locs, " and ")
    between[loc] = (bloc1, bloc2)
    return loc, bloc1, bloc2
end

function parse_offset(line)
    if line_type(line) != OFFSET
        println("Dispatch error!")
        return
    end

    loc, unparsed_offset_to_loc = split(line, " is ")
    unparsed_offset, to_loc = split(unparsed_offset_to_loc, " from ")
    unp_off1, unp_off2 = split(unparsed_offset, ",")

    off1 = parse(Int, unp_off1[2:end])
    off2 = parse(Int, unp_off2[2:end])

    if unp_off1[1] == '-'
        off1 *= -1
    end

    if unp_off2[1] == '-'
        off2 *= -1
    end

    offset[loc] = (to_loc, (off1, off2))
    return loc, to_loc, off1, off2
end

function solve()
    n, m = 0, 0
    pos_of_loc = Dict{String, Int}()
    for line in readlines("./input")
        m += 1
        type = line_type(line)

        if type == EXACT
            loc, c1, c2 = parse_exact(line)
            if !haskey(pos_of_loc, loc)
                n += 1
                pos_of_loc[loc] = n
            end
        end

        if type == BETWEEN
            loc, bloc1, bloc2 = parse_between(line)
            if !haskey(pos_of_loc, loc)
                n += 1
                pos_of_loc[loc] = n
            end

            if !haskey(pos_of_loc, bloc1)
                n += 1
                pos_of_loc[bloc1] = n
            end

            if !haskey(pos_of_loc, bloc2)
                n += 1
                pos_of_loc[bloc2] = n
            end
        end

        if type == OFFSET
            loc, to_loc, off1, off2 = parse_offset(line)
            if !haskey(pos_of_loc, loc)
                n += 1
                pos_of_loc[loc] = n
            end

            if !haskey(pos_of_loc, to_loc)
                n += 1
                pos_of_loc[to_loc] = n
            end
        end
    end

    n = length(pos_of_loc)

    A = Matrix{Float64}(undef, 0, n)
    bx, by = zeros(m, 1), zeros(m, 1)
    cnt = 1
    for line in readlines("./input")
        type = line_type(line)

        if type == EXACT
            loc, c1, c2 = parse_exact(line)
            new_l = zeros(1, n)
            new_l[pos_of_loc[loc]] = 1
            bx[cnt] = c1
            by[cnt] = c2 
        end

        if type == BETWEEN
            a, b, c = parse_between(line)
            new_l = zeros(1, n)
            new_l[pos_of_loc[a]] = 2
            new_l[pos_of_loc[b]] = -1
            new_l[pos_of_loc[c]] = -1
        end

        if type == OFFSET
            a, b, offx, offy = parse_offset(line)
            new_l = zeros(1, n)
            new_l[pos_of_loc[a]] = 1
            new_l[pos_of_loc[b]] = -1
            bx[cnt] = offx
            by[cnt] = offy
        end

        A = [A; new_l]
        cnt += 1
    end
    # println(A)

    solx = A \ bx
    soly = A \ by

    sx, sy = solx[pos_of_loc["X"]], soly[pos_of_loc["X"]]
    println("$sx, $sy")
end

function main()
    solve()
end

main()