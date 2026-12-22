package aoc

HasTree :: Grid(bool)

@(private = "file")
load_grid :: proc(lines: []string) -> HasTree {
	grid := grid_init(bool, len(lines), len(lines[0]))

	for row in 0 ..< len(lines) {
		for col in 0 ..< len(lines[row]) {
			if lines[row][col] == '#' {
				grid_set(&grid, row, col, true)
			}
		}
	}

	return grid
}

@(private = "file")
count_squares :: proc(grid: ^HasTree) -> (squares: int) {
	for row in 0 ..< grid.rows {
		for col in 0 ..< grid.cols {
			has_tree, _ := grid_get(grid, row, col)
			if !has_tree do continue

			for j := col + 1; j < grid.cols; j += 1 {
				has_tree, _ = grid_get(grid, row, j)
				if !has_tree do continue

				// we found an edge. try to see if this is part of a square
				bottom_left, _ := grid_get(grid, row + j - col, col)
				bottom_right, _ := grid_get(grid, row + j - col, j)
				if bottom_left && bottom_right {
					squares += 1
				}
			}
		}
	}
	return
}

day_3_part_1 :: proc() -> (result: int, err: Aoc_Error) {
	filename := "data/inputs/day_3.txt"
	lines := file_read_all_lines(filename) or_return
	grid := load_grid(lines)
	result = count_squares(&grid)
	return
}

import "core:testing"

@(test)
count_squares_test :: proc(t: ^testing.T) {
	// one square
	lines: []string = {".#..#", ".....", ".....", ".#..#", "....."}
	grid := load_grid(lines)
	defer grid_delete(&grid)
	testing.expect_value(t, count_squares(&grid), 1)

	// 5 squares
	lines2: []string = {"#.#.#", ".....", "#.#.#", ".....", "#.#.#"}
	grid = load_grid(lines2)
	testing.expect_value(t, count_squares(&grid), 5)
}
