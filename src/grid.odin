package aoc

/// A 2d grid represented as a flat 1d array
Grid :: struct($T: typeid) {
	values: [dynamic]T,
	rows:   int,
	cols:   int,
}

grid_init :: proc($T: typeid, rows: int, cols: int) -> Grid(T) {
	return {values = make([dynamic]T, rows * cols, rows * cols), rows = rows, cols = cols}
}

grid_delete :: proc(grid: ^Grid($T)) {
	delete(grid.values)
}

grid_get :: proc(grid: ^Grid($T), row: int, col: int) -> (value: T, ok: bool) {
	if row >= grid.rows || col >= grid.cols do return

	offset := row * grid.cols + col
	return grid.values[offset], true
}

grid_set :: proc(grid: ^Grid($T), row: int, col: int, value: T) -> (ok: bool) {
	if row >= grid.rows || col >= grid.cols do return

	offset := row * grid.cols + col
	grid.values[offset] = true
	return true
}
