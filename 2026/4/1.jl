

function solve_barcode(s)
    n = length(s)
    
    for k in 1:n
        d = Dict{Int, Set{Char}}()
        for i in 0:k-1
            d[i] = Set{Char}()

            l = 0
            while k * l + i < n
                if s[k * l + i + 1] != '?'
                    push!(d[i], s[k * l + i + 1])
                end
                l += 1
            end
        end
    
        ok = true
        for i in 0:k-1
            if length(d[i]) > 1
                ok = false
            end
        end
        # println("Pentru $k, avem: $d -> $ok")

        if ok
            println("$k for $s")
            return k
        end
    end

    # return 1
end

function main()
    lines = readlines("./input")

    total = 0
    for (i, line) in enumerate(lines)
        print(i, ":    ")
        total += solve_barcode(line)
    end

    println("Total is $total")
end


main()