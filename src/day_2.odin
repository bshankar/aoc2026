package aoc

import "core:strings"

@(private = "file")
rune_distance :: proc(color1: rune, color2: rune) -> int {
	i := color_index(color1)
	j := color_index(color2)
	return i < j ? j - 1 : 6 + j - i
}

@(private = "file")
color_index :: proc(color: rune) -> (index: int, ok: bool) #optional_ok {
	for c, i in "roygbv" {
		if color == c {
			return i, true
		}
	}
	return
}

@(private = "file")
program_distance :: proc(program: string) -> (distance, ok: bool) {
	return
}
