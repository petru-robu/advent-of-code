function main()
    line= readline("./input")
    # println(line)
    # println(typeof(line))

    map = Dict([('r', 0), ('o', 1), ('y', 2), ('g', 3), ('b', 4), ('v', 5)])

    batch = 0
    pos_in_batch = 0
    dist = 0
    total_dist = 0
    for ch in line
        # println(batch, pos_in_batch)
        pos = 6 * batch + pos_in_batch
        curr_dist = map[ch] - pos_in_batch

        if curr_dist <= 0
            curr_dist += 6
            batch += 1
        end
        # println(curr_dist)

        pos_in_batch = map[ch]
        total_dist += curr_dist
    end

    println("Total dist is: ", total_dist)
end

main()