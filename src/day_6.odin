package aoc

import "core:fmt"
import "core:strings"

@(private = "file")
Graph :: map[string]map[string]bool

// @(private = "file")
parse_graph :: proc(lines: []string) -> (graph: Graph, err: Aoc_Error) {
	for line in lines {
		res, e := strings.split(line, "-")

		if e != nil || len(res) != 2 {
			err = strings.concatenate({"Unable to parse `-`: ", line})
			return
		}

		left := res[0]
		rights, e1 := strings.split(res[1], ",")
		if len(rights) == 0 {
			err = strings.concatenate({"Orphan vertices are not allowed: ", line})
			return
		}

		for right in rights {
			m := graph[left]
			m[right] = true
			graph[left] = m

			m = graph[right]
			m[left] = true
			graph[right] = m
		}
	}
	return
}

/// Start peeling the outer layers of the graph with 2-3 edges in each iteration
/// leaving only the center vertex at the end
// @(private = "file")
find_center :: proc(graph: Graph) -> (center: string, err: Aoc_Error) {
	graph := graph
	for len(graph) > 1 {
		// collect outer vertices
		outer_vertices: map[string]bool
		for v in graph {
			if len(graph[v]) == 4 do continue
			outer_vertices[v] = true
		}

		// remove outer vertices from the graph
		for ov in outer_vertices {
			for v in graph[ov] do delete_key(&graph[v], ov)
			delete_key(&graph, ov)
		}
	}

	if len(graph) == 1 {
		for v in graph {
			return v, nil
		}
	} else {
		err = "Graph didn't have a center"
	}
	return
}

day_6_part_1 :: proc() -> (result: string, err: Aoc_Error) {
	filename := "data/inputs/day_6.txt"
	lines := file_read_all_lines(filename) or_return
	graph := parse_graph(lines) or_return
	result = find_center(graph) or_return
	return
}

import "core:testing"

@(test)
parse_graph_test :: proc(t: ^testing.T) {
	graph, err := parse_graph({"7-8", "6-9,8", "1-4,6", "5-7,6,2", "9-2,4", "3-1", "8-3"})
	testing.expect_value(t, err, nil)
	testing.expect_value(t, len(graph["6"]), 4)
}

@(test)
find_center_test :: proc(t: ^testing.T) {
	graph, err := parse_graph({"7-8", "6-9,8", "1-4,6", "5-7,6,2", "9-2,4", "3-1", "8-3"})
	testing.expect_value(t, err, nil)

	center, e := find_center(graph)
	testing.expect_value(t, e, nil)
	testing.expect_value(t, center, "6")
}
