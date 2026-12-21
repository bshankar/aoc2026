package aoc

import "core:strings"

@(private = "file")
color_distance :: proc(color1: u8, color2: u8) -> (distance: int, err: Aoc_Error) {
	i := color_index(color1) or_return
	j := color_index(color2) or_return

	return i < j ? j - i : 6 + j - i, nil
}

@(private = "file")
color_index :: proc(color: u8) -> (index: int, err: Aoc_Error) {
	pattern := "roygbv"
	for i in 0 ..< len(pattern) {
		if color == pattern[i] {
			return i, nil
		}
	}

	return -1, "Invalid color"
}

@(private = "file")
program_distance :: proc(program: string) -> (distance: int = 0, err: Aoc_Error) {
	program := strings.concatenate({"r", program})
	defer delete(program)

	for i in 0 ..< len(program) - 1 {
		color1 := program[i]
		color2 := program[i + 1]
		distance += color_distance(color1, color2) or_return
	}

	return
}

day_2_part_1 :: proc() -> (result: int, err: Aoc_Error) {
	filename := "data/inputs/day_2.txt"
	lines := file_read_all_lines(filename) or_return
	result = program_distance(lines[0]) or_return
	return
}

import "core:testing"

@(test)
color_distance_test :: proc(t: ^testing.T) {
	d, err := color_distance('r', 'r')
	testing.expect_value(t, err, nil)
	testing.expect_value(t, d, 6)

	d, err = color_distance('r', 'y')
	testing.expect_value(t, err, nil)
	testing.expect_value(t, d, 2)

	d, err = color_distance('o', 'b')
	testing.expect_value(t, err, nil)
	testing.expect_value(t, d, 3)

	// wrap around distances
	d, err = color_distance('y', 'r')
	testing.expect_value(t, err, nil)
	testing.expect_value(t, d, 4)

	d, err = color_distance('v', 'r')
	testing.expect_value(t, err, nil)
	testing.expect_value(t, d, 1)

	// invalid
	d, err = color_distance('v', 'k')
	testing.expect_value(t, err, "Invalid color")
}

@(test)
program_distance_test :: proc(t: ^testing.T) {
	d, err := program_distance("roygbv")
	testing.expect_value(t, err, nil)
	testing.expect_value(t, d, 11)

	d, err = program_distance("vbgyor")
	testing.expect_value(t, err, nil)
	testing.expect_value(t, d, 30)

	d, err = program_distance("vvvvvv")
	testing.expect_value(t, err, nil)
	testing.expect_value(t, d, 35)
}
