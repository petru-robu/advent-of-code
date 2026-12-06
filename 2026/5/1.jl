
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


function read()
    line = readline("./input")
    buttons = split(line)
    return buttons
end

function main()
    buttons = read()
    println(buttons)    

    n = length(buttons)

    idx = Dict{Int, String}(i => buttons[i] for i in 1:n)
    println(idx)

    val = 0
    s = Set{Int}()
    for i in 1:n
        pv1 = apply(idx[i], val)
        push!(s, pv1)
        for j in 1:n
            pv2 = apply(idx[j], pv1)
            push!(s, pv2)
            for k in 1:n
                pv3 = apply(idx[k], pv2)
                push!(s, pv3)
            end
        end
    end

    println("Total is: ", sum(s))
end

main()