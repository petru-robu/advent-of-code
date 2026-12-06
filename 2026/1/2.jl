lines = readlines("./input")
numbers = parse.(Int, lines)

# println(numbers)

freq = Dict{Int, Int}()
for num in numbers
    freq[num] = get(freq, num, 0) + 1
end

sorted_freq = sort(collect(freq), by = x -> (-1) * x.second, rev = true)
top3 = sorted_freq[1:3]
println(top3)
println(prod(x->x.first, top3))