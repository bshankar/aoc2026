package aoc

import "core:strconv"
import "core:strings"

@(private = "file")
Cond :: proc(a: int, b: int) -> bool

@(private = "file")
top_3_by :: proc(counts: map[int]int, cond: Cond) -> [3]int {
	most_frequent: [3]int
	max_counts: [3]int
	if cond == greater_than {
		max_counts[0] = max(int)
		max_counts[1] = max(int)
		max_counts[2] = max(int)
	}

	for n, c in counts {
		for i in 0 ..< 3 {
			if cond(max_counts[i], c) {
				// shift the sub array right
				for j := 1; j >= i; j -= 1 {
					max_counts[j + 1] = max_counts[j]
					most_frequent[j + 1] = most_frequent[j]
				}

				// insert new max value
				max_counts[i] = c
				most_frequent[i] = n
				break
			}
		}
	}
	return most_frequent
}

@(private = "file")
get_frequencies :: proc(numbers: []int) -> map[int]int {
	counts: map[int]int
	defer delete(counts)

	for n in numbers {
		counts[n] += 1
	}
	return counts
}

@(private = "file")
day_1_helper :: proc(numbers: []int, cond: Cond) -> int {
	counts := get_frequencies(numbers)
	most_frequent := top_3_by(counts, cond)
	return most_frequent[0] * most_frequent[1] * most_frequent[2]
}

@(private = "file")
day_1 :: proc(cond: Cond) -> (result: int, err: Aoc_Error) {
	filename := "data/inputs/day_1.txt"
	lines := file_read_all_lines(filename) or_return

	numbers: [dynamic]int
	for line in lines {
		n, ok := strconv.parse_int(line)
		if !ok {
			err = strings.concatenate({"Failed to parse number"})
			return
		}
		append(&numbers, n)
	}
	result = day_1_helper(numbers[:], cond)
	return
}

@(private = "file")
less_than :: proc(a: int, b: int) -> bool {
	return a < b
}

@(private = "file")
greater_than :: proc(a: int, b: int) -> bool {
	return a > b
}

day_1_part_1 :: proc() -> (result: int, err: Aoc_Error) {
	return day_1(less_than)
}

day_1_part_2 :: proc() -> (result: int, err: Aoc_Error) {
	return day_1(greater_than)
}

import "core:testing"

@(test)
day_1_part_1_test :: proc(t: ^testing.T) {
	testing.expect_value(t, day_1_helper({1, 2, 3}, less_than), 6)
	testing.expect_value(t, day_1_helper({1, 3, 3, 4, 4, 4}, less_than), 12)
}

@(test)
day_1_part_2_test :: proc(t: ^testing.T) {
	testing.expect_value(t, day_1_helper({1, 2, 3}, greater_than), 6)
	testing.expect_value(t, day_1_helper({2, 3, 3, 4, 4, 4, 5, 5, 5, 5}, greater_than), 24)
}
