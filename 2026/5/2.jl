s = Set{Int}()
visited = Set{Tuple{Int, Int}}()

function apply(button, value)
    parsed = button[2:end-1]

    if parsed[1] == '*'
        return value * parse(Int, parsed[2:end])
    end

    if parsed[1] == '/'
        return fld(value, parse(Int, parsed[2:end]))
    end

    if contains(parsed, "->")
        toks = split(parsed, "->")
        str_val = replace(string(value), toks[1] => toks[2])
        return parse(Int, str_val)
    end

    if parsed == "oct"
        return parse(Int, string(value, base=8))
    end

    if parsed == "bksp"
        return fld(value, 10)
    end

    if value == 0
        return parse(Int, parsed)
    end

    return parse(Int, string(value) * parsed)
end

function safe_apply(button, value)
    res = apply(button, value)
    return length(string(res)) <= 4 ? res : value
end

function is_valid(button, value)
    res = apply(button, value)
    return length(string(res)) <= 4
end

function read()
    line = readline("./input")
    buttons = split(line)
    return buttons
end


function compute(step, curr_val, idx, n)
    push!(s, curr_val)

    if step == 50 || (step, curr_val) in visited
        return
    end 

    push!(visited, (step, curr_val))

    for i in 1:n
        if is_valid(idx[i], curr_val)
            compute(step+1, safe_apply(idx[i], curr_val), idx, n)
        end
    end
end

function main()
    buttons = read()
    # println(buttons)    

    n = length(buttons)

    idx = Dict{Int, String}(i => buttons[i] for i in 1:n)
    # println(idx)

    val = 0
    compute(0, val, idx, n)
    
    println("Total is: ", sum(s))
end


main()