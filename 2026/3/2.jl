function read_matrix()
    lines = readlines("./input")
    # print(typeof(lines))
    n = length(lines)
    m = length(lines[1])
    grid = Matrix{Char}(undef, n, m)
    for (i, line) in enumerate(lines)
        for (j, ch) in enumerate(line)
            grid[i, j] = ch
        end
    end
    println(grid, typeof(grid))
    return (n, m, grid)
end

function main()
    n, m, grid = read_matrix()
    squares = 0

    for i in 1:n
        for j in 1:m
            for alpha in 1:min(m-j, n-i)
                for r in 0:alpha-1
                    p1 = (i, j+r)
                    p2 = (i+r, j+alpha)
                    p3 = (i+alpha-r, j)
                    p4 = (i+alpha, j+alpha-r)
                    if grid[p1...] == '#' && grid[p2...] == '#' && 
                        grid[p3...] == '#' && grid[p4...] == '#'
                        squares += 1
                    end
                end
            end
        end
    end

    println("No. of squares: ", squares)
end

main()