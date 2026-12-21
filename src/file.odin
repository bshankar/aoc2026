package aoc

import "core:os"
import "core:strings"

Aoc_Error :: union {
	string,
}

/// Read all lines at once into a slice of strings
/// warning: Use only with small files
file_read_all_lines :: proc(filepath: string) -> (lines: []string, err: Aoc_Error) {
	data, e := os.read_entire_file(filepath, context.allocator)
	if e != nil {
		err = strings.concatenate({"Couldn't read file: ", filepath})
		return
	}

	result: [dynamic]string
	it := strings.trim_space(string(data))
	for line in strings.split_lines(it) {
		append(&result, line)
	}

	lines = result[:]
	return
}
