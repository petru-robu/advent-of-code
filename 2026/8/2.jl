
function next_step(curr, n)
    return curr * reverse(curr[n:2*n-1])
end


function precompute_lengths(seed_len, target_end)
    lengths = [seed_len]
    step = 1

    while lengths[end] < target_end
        prev_len = lengths[end]

        slice_start = step
        slice_end = min(2 * step - 1, prev_len)
        added_len = max(0, slice_end - slice_start + 1)

        push!(lengths, prev_len + added_len)
        step += 1
    end

    return step, lengths
end


function get_at_idx(k, seed, lengths)
    while k > lengths[1]                    
        i = searchsortedfirst(lengths, k)   
        step = i - 1                        
        prev_len = lengths[step]            
        offset = k - prev_len
        slice_end = min(2step - 1, prev_len)
        k = slice_end - offset + 1          
    end
    return seed[k]
end

function main()
    lines = readlines("./input")
    seed = String(split(lines[1], ": ")[2])
    unp_start = split(lines[2], ": ")[2]
    unp_len = split(lines[3], ": ")[2]
    start = parse(Int, unp_start)
    start += 100000000000000
    len = parse(Int, unp_len)

    curr = seed
    step = 1

    max_step, lengths = precompute_lengths(length(seed), start + len)
    
    for k in (start):(start+len-1)
        ch = get_at_idx(k, seed, lengths)
        print(ch)
    end
end

main()