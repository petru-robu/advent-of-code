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

    # println(loc)
    # println(c1)
    # println(c2)
    coords[loc] = (c1, c2)
end

function parse_between(line)
    if line_type(line) != BETWEEN
        println("Dispatch error!")
        return
    end
    
    loc, unparsed_locs = split(line, " is between ")
    bloc1, bloc2 = split(unparsed_locs, " and ")

    # println(loc)
    # println(bloc1)
    # println(bloc2)
    between[loc] = (bloc1, bloc2)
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

    # println(loc)
    # println(to_loc)
    # println(off1)
    # println(off2)

    offset[loc] = (to_loc, (off1, off2))
end

function parse_line(line)
    type = line_type(line)

    if type == EXACT
        parse_exact(line)
    end

    if type == BETWEEN
        parse_between(line)
    end

    if type == OFFSET
        parse_offset(line)
    end
end

function read_and_parse()
    for line in readlines("./input")
        parse_line(line)
    end
end

function find_position(loc)
    if haskey(coords, loc)
        return coords[loc]
    end

    if haskey(offset, loc)
        to_loc, (dx, dy) = offset[loc]
        loc_pos = find_position(to_loc)

        println("Offset to $to_loc, $dx, $dy -> $loc_pos")

        coords[loc] = (loc_pos[1] + dx, loc_pos[2] + dy)
        return coords[loc]
    end

    if haskey(between, loc)
        A, B = between[loc]
        posA = find_position(A)
        posB = find_position(B)

        println("BETWEEN $A, $B, -> $posA and $posB")

        coords[loc] = (fld(posA[1] + posB[1], 2), fld(posA[2] + posB[2], 2))
        return coords[loc]
    end

    println("UNKNOWN")
end


function main()
    # parse_exact("A is at 10606,13707")
    # parse_between("SHOVEL is between F and C")
    # parse_offset("G is +17,-3 from H")

    read_and_parse()

    # println(coords)
    # println(between)
    # println(offset)

    ps = find_position("X")
    println(ps)
end

main()