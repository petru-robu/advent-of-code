function main()
    map = Dict([('r', 6), ('o', 1), ('y', 2), ('g', 3), ('b', 4), ('v', 5)])
    line= readline("./input")

    counts = Dict{Char, Int}()
    for color in keys(map)
        counts[color] = 0
    end

    for ch in line
        counts[ch] = get(counts, ch, 0) + 1
    end    
    
    sorted_colors = sort(collect(map), by = last, rev = true)
    total = 0
    last_present = 'w'
    for (color, rank) in sorted_colors
        if counts[color] > 0
            total += 6 * (counts[color] - 1)
            if color == 'r'
                total += 6
            end

            if last_present != 'w'
                dist = rank - map[last_present] + 6
                total += dist
            end

            last_present = color
        end
        # println("Color: ", color)
        # println("Total: ", total)

    end

    println("Total dist is: ", total)
end


main()