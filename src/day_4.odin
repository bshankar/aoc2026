package aoc

import "core:strings"

/// Find the minimal pattern that can produce a barcode
@(private = "file")
min_pattern :: proc(barcode: string) -> (pattern: string) {
	for w := 1; w <= len(barcode); w += 1 {
		pat := barcode[0:w]
		match_failed := false

		for start := w; start < len(barcode); start += w {
			end := min(start + w, len(barcode))
			next_pat, ok := update_pattern(pat, barcode[start:end])
			if !ok {
				match_failed = true
				break
			}
			pat = next_pat
		}

		if !match_failed do return pat
	}

	return
}

update_pattern :: proc(pat: string, substring: string) -> (updated: string, ok: bool) {
	updated = pat

	for i in 0 ..< len(substring) {
		if pat[i] == substring[i] || substring[i] == '?' {
			continue
		} else if pat[i] == '?' {
			updated = strings.concatenate(
				{updated[0:i], strings.clone_from_bytes({substring[i]}), updated[i + 1:]},
			)
		} else do return
	}

	return updated, true
}

day_4_part_1 :: proc() -> (result: int, err: Aoc_Error) {
	filename := "data/inputs/day_4.txt"
	lines := file_read_all_lines(filename) or_return
	for line in lines do result += len(min_pattern(line))
	return
}

day_4_part_2 :: proc() -> (result: int, err: Aoc_Error) {
	filename := "data/inputs/day_4.txt"
	lines := file_read_all_lines(filename) or_return
	barcode := strings.join(lines, "")
	return len(min_pattern(barcode)), nil
}

import "core:testing"

@(test)
update_pattern_test :: proc(t: ^testing.T) {
	// must fail
	pat, ok := update_pattern("??ak", "a?ab")
	testing.expect(t, !ok)

	pat, ok = update_pattern("??a?", "a?ab")
	testing.expect(t, ok)
	testing.expect_value(t, pat, "a?ab")

	pat, ok = update_pattern("?", "a")
	testing.expect(t, ok)
	testing.expect_value(t, pat, "a")
}

@(test)
min_pattern_test :: proc(t: ^testing.T) {
	testing.expect_value(t, min_pattern("aaaaaa"), "a")
	testing.expect_value(t, min_pattern("abaaaa"), "abaaa")

	testing.expect_value(t, min_pattern("?a"), "a")
	testing.expect_value(t, min_pattern("?a???b"), "?ab")
}
