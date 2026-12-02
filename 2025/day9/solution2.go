package day9

import (
	"bufio"
	"log"
	"os"
	"strconv"
	"strings"
)

func Solve2() int {
	file, err := os.Open("2025/day9/input.txt")
	if err != nil {
		log.Fatalf("error opening file: %v", err)
	}

	scanner := bufio.NewScanner(file)

	coords := [][]int{}
	coordsByY := make(map[int][]int)
	coordsByX := make(map[int][]int)
	for scanner.Scan() {
		line := scanner.Text()
		parts := strings.Split(line, ",")
		x, _ := strconv.Atoi(parts[0])
		y, _ := strconv.Atoi(parts[1])
		coords = append(coords, []int{x, y})
		coordsByX[x] = append(coordsByX[x], y)
		coordsByY[y] = append(coordsByY[y], x)
	}

	res := 0
	for i := range coords {
		for j := i + 1; j < len(coords); j++ {
			if isValid(coords[i], coords[j], &coordsByX) {
				res = max(res, area(coords[i], coords[j]))
			}
		}
	}

	return res
}

func isValid(c1, c2 []int, coordsByX *map[int][]int) bool {
	minX, maxX := min(c1[0], c2[0]), max(c1[0], c2[0])
	minY, maxY := min(c1[1], c2[1]), max(c1[1], c2[1])

	topLeftValid, topRightValid, bottomLeftValid, bottomRightValid := false, false, false, false

	// check top left valid (minX, minY)
	if (c1[0] == minX && c1[1] == minY) || (c2[0] == minX && c2[1] == minY) {
		topLeftValid = true
	} else {
		for x, ys := range *coordsByX {
			if x <= minX {
				for _, y := range ys {
					if y <= minY {
						topLeftValid = true
					}
				}
			}
		}
	}

	// top right valid (maxX, minY)
	if (c1[0] == maxX && c1[1] == minY) || (c2[0] == maxX && c2[1] == minY) {
		topRightValid = true
	} else {
		for x, ys := range *coordsByX {
			if x >= maxX {
				for _, y := range ys {
					if y <= minY {
						topRightValid = true
					}
				}
			}
		}
	}

	// bottom left valid (minX, maxY)
	if (c1[0] == minX && c1[1] == maxY) || (c2[0] == minX && c2[1] == maxY) {
		bottomLeftValid = true
	} else {
		for x, ys := range *coordsByX {
			if x <= minX {
				for _, y := range ys {
					if y >= maxY {
						bottomLeftValid = true
					}
				}
			}
		}
	}

	// bottom right valid (maxX, maxY)
	if (c1[0] == maxX && c1[1] == maxY) || (c2[0] == maxX && c2[1] == maxY) {
		bottomRightValid = true
	} else {
		for x, ys := range *coordsByX {
			if x >= maxX {
				for _, y := range ys {
					if y >= maxY {
						bottomRightValid = true
					}
				}
			}
		}
	}

	return topLeftValid && topRightValid && bottomLeftValid && bottomRightValid
}
