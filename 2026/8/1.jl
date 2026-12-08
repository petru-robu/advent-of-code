
function next_step(curr, n)
    return curr * reverse(curr[n:2*n-1])
end

function main()
    lines = readlines("./input")
    seed = String(split(lines[1], ": ")[2])
    unp_start = split(lines[2], ": ")[2]
    unp_len = split(lines[3], ": ")[2]
    start = parse(Int, unp_start)
    len = parse(Int, unp_len)

    curr = seed
    step = 1
    
    while length(curr) < start + len
        # println(curr)
        curr = next_step(curr, step)
        step += 1
    end

    println(curr[start:start+len-1])

end

main()