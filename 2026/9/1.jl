function printmat(A)
    for row in eachrow(A)
        println(String(row))
    end
    println()
    println()
end

function check_possible(A, ch, i, j)
    n, m = size(A)
    hasleft = (j > 1)
    hasright = (j < m)
    hasup = (i > 1)
    hasdown = (i < n)

    left = hasleft ? A[i, j-1] : '#'
    right = hasright ? A[i, j+1] : '#'
    up = hasup ? A[i-1, j] : '#'
    down = hasdown ? A[i+1, j] : '#'

    if ch == 'F'
        if left == '-' || left == 'L' || left == 'F'
            return false
        end

        if right == '|' || right == 'L' || right == 'F' || right == '#'
            return false
        end

        if down == '-' || down == '7' || down == 'F' || down == '#'
            return false
        end

        if up == '|' || up == 'F' || up == '7'
            return false
        end
    end

    if ch == '7'
        if left == '|' || left == '7' || left == 'J' || left == '#'
            return false
        end

        if right == '-' || right == '7' || right == 'J'
            return false
        end

        if down == '-' || down == '7' || down == 'F' || down == '#'
            return false
        end

        if up == '|' || up == 'F' || up == '7'
            return false
        end
    end

    if ch == 'L'
        if left == '-' || left == 'L' || left == 'F'
            return false
        end

        if right == '|' || right == 'L' || right == 'F' || right == '#'
            return false
        end

        if down == '|' || down == 'L' || down == 'J'
            return false
        end

        if up == '-' || up == 'L' || up == 'J' || up == '#'
            return false
        end
    end

    if ch == 'J'
        if left == '|' || left == '7' || left == 'J' || left == '#'
            return false
        end

        if right == '-' || right == '7' || right == 'J'
            return false
        end

        if down == '|' || down == 'L' || down == 'J'
            return false
        end

        if up == '-' || up == 'L' || up == 'J' || up == '#'
            return false
        end
    end

    if ch == '-'
        if left == '|' || left == '7' || left == 'J' || left == '#'
            return false
        end

        if right == '|' || right == 'L' || right == 'F' || right == '#'
            return false
        end

        if down == '|' || down == 'L' || down == 'J'
            return false
        end

        if up == '|' || up == 'F' || up == '7'
            return false
        end
    end

    if ch == '|'
        if left == '-' || left == 'L' || left == 'F'
            return false
        end

        if right == '-' || right == '7' || right == 'J'
            return false
        end

        if down == '-' || down == '7' || down == 'F' || down == '#'
            return false
        end

        if up == '-' || up == 'L' || up == 'J' || up == '#'
            return false
        end
    end
    return true
end

function decide_for_empty(A, n)
    changed = false

    for i in 1:n
        for j in 1:n
            if A[i, j] == '.'
                p1 = check_possible(A, 'F', i, j)
                p2 = check_possible(A, '7', i, j)
                p3 = check_possible(A, 'L', i, j)
                p4 = check_possible(A, 'J', i, j)
                p5 = check_possible(A, '-', i, j)
                p6 = check_possible(A, '|', i, j)

                if p1 + p2 + p3 + p4 + p5 + p6 == 0
                    println("Contradiction at ($i, $j)")
                elseif p1 + p2 + p3 + p4 + p5 + p6 == 1
                    if p1
                        A[i, j] = 'F'
                    elseif p2
                        A[i, j] = '7'
                    elseif p3
                        A[i, j] = 'L'
                    elseif p4
                        A[i, j] = 'J'
                    elseif p5
                        A[i, j] = '-'
                    else
                        A[i, j] = '|'
                    end
                    changed = true
                end
            end
        end
    end

    return changed
end


function score(A, n)
    score_pipe = Dict{Char, Int64}(
        '|' => 2,
        '-' => 3,
        'F' => 5,
        '7' => 7,
        'L' => 11,
        'J' => 13
    )

    total_score = 0
    for i in 1:n
        for j in 1:n
            total_score += get(score_pipe, A[i, j], 0) * (1 + (i - 1) + 1000 * (j - 1))
        end
    end

    return total_score
end

function main()
    lines = readlines("./input")
    n = length(lines)
    A = fill('.', n, n)

    for (i, line) in enumerate(lines)
        for (j, ch) in enumerate(line)
            A[i, j] = ch
        end
    end 

    printmat(A)

    changed = true
    while changed
        changed = false
        changed |= decide_for_empty(A, n)
    end

    printmat(A)
    println(score(A, n))
end

main()