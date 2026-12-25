package aoc

import "core:fmt"
import "core:strconv"
import "core:strings"

@(private = "file")
Button_Append :: struct {
	value: int,
}

@(private = "file")
Button_Multiply :: struct {
	value: int,
}

@(private = "file")
Button_Divide :: struct {
	value: int,
}

@(private = "file")
Button_Replace :: struct {
	from: int,
	to:   int,
}

@(private = "file")
Button_Oct :: struct {}
@(private = "file")
Button_Backspace :: struct {}

@(private = "file")
Button :: union #no_nil {
	Button_Append,
	Button_Multiply,
	Button_Divide,
	Button_Replace,
	Button_Oct,
	Button_Backspace,
}

@(private = "file")
parse_int :: proc(s: string) -> (result: int, err: Aoc_Error) {
	value, ok := strconv.parse_int(s)
	if !ok {
		err = strings.concatenate({"Unable to parse int: ", s})
		return
	}
	result = value
	return
}

@(private = "file")
button_parse :: proc(s: string) -> (button: Button, err: Aoc_Error) {
	if s[0] != '[' || s[len(s) - 1] != ']' {
		err = strings.concatenate({"Buttons should contain brackets []: ", s})
		return
	}
	s := s[1:len(s) - 1]
	if s == "" {
		err = "Button cannot be empty"
		return
	}

	if s[0] == '*' {
		button = Button_Multiply {
			value = parse_int(s[1:]) or_return,
		}
	} else if s[0] == '/' {
		button = Button_Divide {
			value = parse_int(s[1:]) or_return,
		}
	} else if s == "oct" {
		button = Button_Oct{}
	} else if s == "bksp" {
		button = Button_Backspace{}
	} else {
		res := strings.split(s, "->")
		switch len(res) {
		case 1:
			{
				button = Button_Append {
					value = parse_int(res[0]) or_return,
				}
			}
		case 2:
			{
				button = Button_Replace {
					from = parse_int(res[0]) or_return,
					to   = parse_int(res[1]) or_return,
				}
			}
		case:
			{
				err = strings.concatenate({"Unknown button: ", s})
				return
			}
		}
	}
	return
}

@(private = "file")
decimal_to_octal :: proc(n: int) -> (result: int) {
	loc := 1
	for n := n; n > 0; n /= 8 {
		result = result + (n % 8) * loc
		loc *= 10
	}
	return result
}

@(private = "file")
button_exec :: proc(input: int, button: Button) -> (output: int, err: Aoc_Error) {
	switch v in button {
	case Button_Append:
		output = input * 10 + button.(Button_Append).value
	case Button_Multiply:
		output = input * button.(Button_Multiply).value
	case Button_Divide:
		{
			value := button.(Button_Divide).value
			if value == 0 {
				err = "Can't divide by zero"
				return
			}
			output = input / button.(Button_Divide).value
		}
	case Button_Replace:
		{
			from := button.(Button_Replace).from
			to := button.(Button_Replace).to

			from_buf, to_buf: [1]u8
			input_buf: [16]u8 // assume input has <= 16 digits
			from_str := strconv.write_int(from_buf[:], i64(from), 10)
			to_str := strconv.write_int(to_buf[:], i64(to), 10)
			input_str := strconv.write_int(input_buf[:], i64(input), 10)
			result, _ := strings.replace(input_str, from_str, to_str, -1)
			output = parse_int(result) or_return
		}
	case Button_Oct:
		output = decimal_to_octal(input)
	case Button_Backspace:
		output = input / 10
	}
	return
}

@(private = "file")
search_unique_outputs :: proc(
	buttons: []Button,
	input: int = 0,
	max_depth: int = 3,
) -> (
	outputs: map[int]bool,
	err: Aoc_Error,
) {
	outputs_by_depth: [16]map[int]bool
	root: map[int]bool
	root[input] = true
	outputs_by_depth[0] = root

	for depth := 0; depth < max_depth; depth += 1 {
		for o in outputs_by_depth[depth] {
			for b in buttons {
				output := button_exec(o, b) or_return
				outputs_by_depth[depth + 1][output] = true
				outputs[output] = true
			}
		}
	}

	return
}

@(private = "file")
search_unique_outputs_by_display :: proc(
	buttons: []Button,
	input: int = 0,
	max_display: int = 9999,
) -> (
	outputs: map[int]bool,
	err: Aoc_Error,
) {
	outputs_by_depth: [16]map[int]bool
	root: map[int]bool
	root[input] = true
	outputs_by_depth[0] = root

	for depth := 0; len(outputs_by_depth[depth]) > 0; depth += 1 {
		for o in outputs_by_depth[depth] {
			for b in buttons {
				output := button_exec(o, b) or_return
				if output <= max_display && !outputs[output] {
					outputs_by_depth[depth + 1][output] = true
					outputs[output] = true
				}
			}
		}
	}

	return
}

day_5_part_1 :: proc() -> (result: int, err: Aoc_Error) {
	filename := "data/inputs/day_5.txt"
	lines := file_read_all_lines(filename) or_return

	button_strs := strings.split(lines[0], " ")
	buttons: [dynamic]Button
	defer delete(buttons)
	for button_str in button_strs {
		append(&buttons, button_parse(button_str) or_return)
	}

	for n in search_unique_outputs(buttons[:]) or_return {
		result += n
	}

	return
}

day_5_part_2 :: proc() -> (result: int, err: Aoc_Error) {
	filename := "data/inputs/day_5.txt"
	lines := file_read_all_lines(filename) or_return

	button_strs := strings.split(lines[0], " ")
	buttons: [dynamic]Button
	defer delete(buttons)
	for button_str in button_strs {
		append(&buttons, button_parse(button_str) or_return)
	}

	for n in search_unique_outputs_by_display(buttons[:]) or_return {
		result += n
	}

	return
}

import "core:testing"

@(test)
button_parse_test :: proc(t: ^testing.T) {
	button, err := button_parse("9")
	testing.expect_value(t, err, "Buttons should contain brackets []: 9")

	button, err = button_parse("[]")
	testing.expect_value(t, err, "Button cannot be empty")

	button, err = button_parse("[9]")
	testing.expect_value(t, err, nil)
	testing.expect_value(t, button, Button_Append{9})

	button, err = button_parse("[*5]")
	testing.expect_value(t, err, nil)
	testing.expect_value(t, button, Button_Multiply{5})

	button, err = button_parse("[/6]")
	testing.expect_value(t, err, nil)
	testing.expect_value(t, button, Button_Divide{6})

	button, err = button_parse("[3->8]")
	testing.expect_value(t, err, nil)
	testing.expect_value(t, button, Button_Replace{from = 3, to = 8})

	button, err = button_parse("[oct]")
	testing.expect_value(t, err, nil)
	testing.expect_value(t, button, Button_Oct{})

	button, err = button_parse("[bksp]")
	testing.expect_value(t, err, nil)
	testing.expect_value(t, button, Button_Backspace{})
}

@(test)
decimal_to_octal_test :: proc(t: ^testing.T) {
	testing.expect_value(t, decimal_to_octal(6), 6)
	testing.expect_value(t, decimal_to_octal(8), 10)
	testing.expect_value(t, decimal_to_octal(150), 226)
}

@(test)
button_exec_test :: proc(t: ^testing.T) {
	output, err := button_exec(0, Button_Append{9})
	testing.expect_value(t, err, nil)
	testing.expect_value(t, output, 9)

	output, err = button_exec(20, Button_Append{9})
	testing.expect_value(t, err, nil)
	testing.expect_value(t, output, 209)

	output, err = button_exec(5, Button_Multiply{9})
	testing.expect_value(t, err, nil)
	testing.expect_value(t, output, 45)

	output, err = button_exec(5, Button_Divide{0})
	testing.expect_value(t, err, "Can't divide by zero")

	output, err = button_exec(5, Button_Divide{2})
	testing.expect_value(t, err, nil)
	testing.expect_value(t, output, 2)

	output, err = button_exec(100, Button_Oct{})
	testing.expect_value(t, err, nil)
	testing.expect_value(t, output, 144)

	output, err = button_exec(101, Button_Replace{from = 1, to = 4})
	testing.expect_value(t, err, nil)
	testing.expect_value(t, output, 404)
}
